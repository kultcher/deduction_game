using System;
using System.Collections.Generic;
using System.Runtime.CompilerServices;

namespace Demonologist.Workshop;

/// <summary>
/// Slice C3 1:1 bit-exact port of workshop/case_eval.gd equivalence-class compilation,
/// sparse private-reading states, listener team priors, class likelihoods, and full
/// posterior marginalization (including _people, _joint, _pivotal, and _expand).
/// Preserves exact IEEE-754 double evaluation order (--tol 0).
/// </summary>
internal static class CaseEvalKernel
{
    /// <summary>Most card states that pack base 3 into a long (3^39 < 2^63 < 3^40).</summary>
    private const int MaxPackedDigits = 39;

    internal sealed class CompiledCaseEntry
    {
        public readonly int UniverseHandle;
        public readonly int NPeople;
        public readonly int K;
        public readonly int[] Team;
        public readonly int[] Group;
        public readonly int[] GroupBits;
        public readonly int[] Rep;
        public readonly double[] Count;
        public readonly byte[] Premise;
        public readonly byte[] Dead;
        public readonly byte[] States;
        public readonly int[] ClassOf;
        public readonly byte[] TestHold;
        public readonly int NumTests;
        public readonly double[] Move;
        public readonly bool MovementOk;
        public readonly double[] Q;
        public readonly byte[] QDynamic;

        public CompiledCaseEntry(
            int universeHandle,
            int nPeople,
            int k,
            int[] team,
            int[] group,
            int[] groupBits,
            int[] rep,
            double[] count,
            byte[] premise,
            byte[] dead,
            byte[] states,
            int[] classOf,
            byte[] testHold,
            int numTests,
            double[] move,
            bool movementOk,
            double[] q,
            byte[] qDynamic)
        {
            UniverseHandle = universeHandle;
            NPeople = nPeople;
            K = k;
            Team = team;
            Group = group;
            GroupBits = groupBits;
            Rep = rep;
            Count = count;
            Premise = premise;
            Dead = dead;
            States = states;
            ClassOf = classOf;
            TestHold = testHold;
            NumTests = numTests;
            Move = move;
            MovementOk = movementOk;
            Q = q;
            QDynamic = qDynamic;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double GodotClamp(double a, double min, double max) =>
        a < min ? min : (a > max ? max : a);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double GodotMax(double a, double b) => a > b ? a : b;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double GodotMin(double a, double b) => a < b ? a : b;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static double Factor(int st, double err, double q) => st switch
    {
        0 => (1.0 - err) + err * q,
        1 => err * q,
        _ => q
    };

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double Odds(double p)
    {
        p = GodotClamp(p, 1e-9, 1.0 - 1e-9);
        return p / (1.0 - p);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static int CategoryRank(double lr, double lrWeak, double lrModerate, double lrStrong)
    {
        if (lr < 1.0 / lrWeak)
        {
            return 0;
        }
        if (lr < lrWeak)
        {
            return 1;
        }
        if (lr < lrModerate)
        {
            return 2;
        }
        if (lr < lrStrong)
        {
            return 3;
        }
        return 4;
    }

    /// <summary>
    /// The Augur's level chances, [cold, warm, hot], for one Demon of the reading's day, the evil
    /// team then and the Marked (Solver.augur_level_probs mirrors it). <paramref name="blob"/> is
    /// [n, minion roles, later count, (hanged, alive mask) per hanging, then (at, near) per person].
    /// </summary>
    internal static double AugurLevelProb(double[] blob, int presOff, int nPeople, int srcIdx, int demonThen, int evilMask, int marked, int level)
    {
        double noHot = 1.0;
        double cold = 1.0;
        double reg = RoleConstraintsKernel.MarkedCheckChance;
        for (int j = 0; j < nPeople; j++)
        {
            if (j == srcIdx)
            {
                continue;
            }
            double at = blob[presOff + 2 * j];
            double near = blob[presOff + 2 * j + 1];
            double h;
            double wm;
            if (j == demonThen)
            {
                h = at;
                wm = near;
            }
            else if ((evilMask & (1 << j)) != 0)
            {
                h = 0.0;
                wm = at;
            }
            else if (j == marked)
            {
                h = reg * at;
                wm = reg * near;
            }
            else
            {
                continue;
            }
            noHot *= 1.0 - h;
            cold *= Math.Max(0.0, 1.0 - h - wm);
        }
        return level switch
        {
            0 => cold,
            1 => Math.Max(0.0, noHot - cold),
            _ => 1.0 - noHot
        };
    }

    /// <summary>A Psychologist-named statement's chance of being true in a world: a good speaker's
    /// holds but for the usual error, an evil one's at the untrusted rate (Michael, Dec 12). By
    /// alignment alone: the world classes key Delusion only for the case's tellers
    /// (RoleConstraintsKernel.CoarseMask), and a named speaker needn't be one, so a speaker's broken
    /// gift stays in the usual error rather than splitting classes the rest of the case never reads.</summary>
    internal static double PsychStatementTrue(WorldEntry w, int speaker, bool convEvil, double untrusted, double fail)
    {
        // A good speaker's statement fails at `fail`: the usual error and, for a gift reading, the
        // deal's broken-gift chance (option (b), Michael, Dec 12), folded in by the packer.
        return SolverKernel.EvilIndex(w, speaker, convEvil) ? untrusted : 1.0 - fail;
    }

    /// <summary>The reading's chance in a world, with the Scion branch (Solver.augur_world_outcome_prob).</summary>
    internal static double AugurWorldProb(double[] blob, int srcIdx, int demon, int evil, int marked, int level)
    {
        if (level < 0 || (srcIdx >= 0 && demon == srcIdx))
        {
            return 0.0;
        }
        int nPeople = (int)blob[0];
        int roles = (int)blob[1];
        int nLater = (int)blob[2];
        int presOff = 3 + 2 * nLater;
        double pA = AugurLevelProb(blob, presOff, nPeople, srcIdx, demon, evil, marked, level);
        int then = demon;
        for (int k = 0; k < nLater; k++)
        {
            int hx = (int)blob[3 + 2 * k];
            int alive = (int)blob[4 + 2 * k];
            if (hx >= 0 && hx != then && then >= 0 && (evil & (1 << hx)) != 0 && (alive & (1 << then)) != 0)
            {
                then = hx;
            }
        }
        if (then == demon)
        {
            return pA;
        }
        double r = 1.0 / (roles > 0 ? roles : Math.Max(1, System.Numerics.BitOperations.PopCount((uint)evil) - 1));
        double pB = AugurLevelProb(blob, presOff, nPeople, srcIdx, then, evil, marked, level);
        return (pA + r * pB) / (1.0 + r);
    }


    public static (int[] Teams, int[] TeamOf) GetOrComputeTeamIndex(
        int universeHandle,
        long[] fallbackWorlds,
        bool currentEpochConvEvil)
    {
        var meta = SolverContext.GetOrCreateUniverseMeta(universeHandle);
        if (!currentEpochConvEvil && meta.HasPlainTeams && meta.PlainTeams != null && meta.PlainTeamOf != null)
        {
            return (meta.PlainTeams, meta.PlainTeamOf);
        }
        if (currentEpochConvEvil && meta.HasCurseTeams && meta.CurseTeams != null && meta.CurseTeamOf != null)
        {
            return (meta.CurseTeams, meta.CurseTeamOf);
        }

        long[] worlds = SolverContext.ResolveWorlds(universeHandle, Array.Empty<int>(), fallbackWorlds);
        int n = worlds.Length;
        var teamsList = new List<int>(64);
        var teamIdx = new Dictionary<int, int>(64);
        int[] teamOf = new int[n];

        for (int i = 0; i < n; i++)
        {
            var w = new WorldEntry(worlds[i]);
            int evil = w.Evil;
            if (w.HasConverted && SolverKernel.EvilIndex(w, w.ConvertedRaw, currentEpochConvEvil))
            {
                evil |= (1 << w.ConvertedRaw);
            }
            if (!teamIdx.TryGetValue(evil, out int idx))
            {
                idx = teamsList.Count;
                teamIdx[evil] = idx;
                teamsList.Add(evil);
            }
            teamOf[i] = idx;
        }

        int[] teams = teamsList.ToArray();
        if (!currentEpochConvEvil)
        {
            meta.PlainTeams = teams;
            meta.PlainTeamOf = teamOf;
            meta.HasPlainTeams = true;
        }
        else
        {
            meta.CurseTeams = teams;
            meta.CurseTeamOf = teamOf;
            meta.HasCurseTeams = true;
        }
        return (teams, teamOf);
    }

    /// <summary>
    /// Flat encoding for GDScript CaseEval._index: [teams.Length, teams[0..T-1], teamOf[0..N-1]].
    /// </summary>
    public static int[] BuildTeamIndexFlat(
        int universeHandle,
        long[] fallbackWorlds,
        bool currentEpochConvEvil)
    {
        var (teams, teamOf) = GetOrComputeTeamIndex(universeHandle, fallbackWorlds, currentEpochConvEvil);
        int[] outBuf = new int[1 + teams.Length + teamOf.Length];
        outBuf[0] = teams.Length;
        Array.Copy(teams, 0, outBuf, 1, teams.Length);
        Array.Copy(teamOf, 0, outBuf, 1 + teams.Length, teamOf.Length);
        return outBuf;
    }

    /// <summary>
    /// 1:1 port of CaseEval.compile equivalence-class construction &amp; movement scoring.
    /// Registers CompiledCaseEntry in SolverContext and returns ccHandle.
    /// Also provides accessors (GetCompiledCaseInts / GetCompiledCaseBytes / GetCompiledCaseDoubles)
    /// so GDScript populates the exact cc Dictionary in 3 flat buffer reads.
    /// </summary>
    public static int CompileEquivalenceClasses(
        int universeHandle,
        long[] fallbackWorlds,
        int[] headerInts,
        byte[] dead,
        byte[] premise,
        byte[] flatTables,
        byte[] flatValids,
        double[] q,
        byte[] qDyn,
        int[] testTargetSpecs,
        int[] moveFactorSpecs,
        double[] moveFactorDoubles,
        int[] forbiddenSpecs)
    {
        // headerInts layout (13 ints):
        //  [0] nPeople
        //  [1] isLive (0/1)
        //  [2] rolesOn (0/1)
        //  [3] hasCurse (0/1)
        //  [4] markedMask (per-person bitmask of people whose Marked status is read)
        //  [5] mediums
        //  [6] unrequitedMove (0/1): a movement factor scores Unrequited holders on their own
        //      column (burdens prototype), so Unrequited worlds split by touched holder
        //  [7] currentEpochConvEvil (0/1)
        //  [8] conclEpochConvEvil (0/1)
        //  [9] k (reports count)
        // [10] movementOk (0/1)
        // [11] curseFrom
        // [12] curseUntil
        int nPeople = headerInts[0];
        bool isLive = headerInts[1] != 0;
        bool rolesOn = headerInts[2] != 0;
        bool hasCurse = headerInts[3] != 0;
        int markedMask = headerInts[4];
        int mediums = headerInts[5];
        bool unrequitedMove = headerInts[6] != 0;
        bool currentEpochConvEvil = headerInts[7] != 0;
        bool conclEpochConvEvil = headerInts[8] != 0;
        int k = headerInts[9];
        bool movementOk = headerInts[10] != 0;
        int curseFrom = headerInts.Length > 11 ? headerInts[11] : 0;
        int curseUntil = headerInts.Length > 12 ? headerInts[12] : 0;

        // Augment markedMask and compute unrequitedMask from movement factors so CoarseMask
        // and the Unrequited split only distinguish people the movement model actually reads.
        int unrequitedMask = 0;
        int mfCount = moveFactorSpecs.Length / 5;
        for (int f = 0; f < mfCount; f++)
        {
            int off = f * 5;
            int fKind = moveFactorSpecs[off];
            if (fKind == 0 && isLive)
            {
                var factor = SolverContext.GetMovementFactor(moveFactorSpecs[off + 1]);
                if (factor != null)
                {
                    markedMask |= LiveActivityKernel.MonitorMarkedMask(factor);
                    if (unrequitedMove && factor.ProfUnrequited.Length == factor.PeopleCount)
                    {
                        for (int p = 0; p < factor.PeopleCount; p++)
                        {
                            if (factor.ProfUnrequited[p] != factor.ProfGood[p])
                            {
                                unrequitedMask |= (1 << p);
                            }
                        }
                    }
                }
            }
            else if (fKind == 2) // augur_crossing: anyone who may have been at or near the place
            {
                double[] blob = SolverContext.GetPresenceWeights(moveFactorSpecs[off + 2]);
                int nAug = (int)blob[0];
                int presOff = 3 + 2 * (int)blob[2];
                for (int p = 0; p < nPeople && p < nAug; p++)
                {
                    if (blob[presOff + 2 * p] > 0.0 || blob[presOff + 2 * p + 1] > 0.0)
                    {
                        markedMask |= (1 << p);
                    }
                }
            }
            else if (fKind == 1) // single-target factor (old movement_model markedRatio)
            {
                int targetIdx = moveFactorSpecs[off + 1];
                bool isMm = moveFactorSpecs[off + 3] != 0;
                if (isMm && targetIdx >= 0 && moveFactorDoubles[f * 2 + 1] != 1.0)
                {
                    markedMask |= (1 << targetIdx);
                }
            }
        }
        // A leading marker quad [-2, -2, k, 0] says the next k specs (ForbiddenStride each) are the background's own
        // (a presented case's public claims, read by the baseline fit) and the rest the case's
        // (its cited cards plus the background). Classes then split on each, so worlds the two
        // fits read differently never share a representative (Codex on #814). Its fourth slot
        // says how many specs after those are the case's readings taken as bare claims (the
        // declaration-only check, CaseEval._fits_over), split on by a bit of their own (#1245).
        // Without the marker the array is the case's alone, as before.
        int[] bgSpecs = null;
        int[] toldSpecs = null;
        if (forbiddenSpecs.Length >= 4 && forbiddenSpecs[0] == -2 && forbiddenSpecs[1] == -2)
        {
            int bgLen = forbiddenSpecs[2] * RoleConstraintsKernel.ForbiddenStride;
            int toldLen = forbiddenSpecs[3] * RoleConstraintsKernel.ForbiddenStride;
            if (bgLen > 0)
                bgSpecs = forbiddenSpecs[4..(4 + bgLen)];
            if (toldLen > 0)
                toldSpecs = forbiddenSpecs[(4 + bgLen)..(4 + bgLen + toldLen)];
            forbiddenSpecs = forbiddenSpecs[(4 + bgLen + toldLen)..];
        }
        bool hasForbidden = isLive && rolesOn && (forbiddenSpecs.Length > 0 || bgSpecs != null || toldSpecs != null);
        long forbiddenStates = 2L * (bgSpecs != null ? 2L : 1L) * (toldSpecs != null ? 2L : 1L);

        long[] worlds = SolverContext.ResolveWorlds(universeHandle, Array.Empty<int>(), fallbackWorlds);
        int n = worlds.Length;

        var (ixTeams, teamOf) = GetOrComputeTeamIndex(universeHandle, worlds, currentEpochConvEvil);
        var (evilBits, _, plainBits) = SolverKernel.GetOrComputeWorldBits(universeHandle, worlds);

        long radix;
        long rmBound;
        unchecked
        {
            radix = (long)SolverBridge.GodotPow(3.0, k);
            rmBound = (1L << nPeople)
                * (nPeople + 2L)
                * (nPeople + 2L)
                * (mediums != 0 ? (1L << nPeople) * 5L : 1L);
            if (hasCurse)
            {
                rmBound *= (nPeople + 1L);
            }
            if (unrequitedMask != 0)
            {
                rmBound *= (nPeople + 1L);
            }
            if (hasForbidden)
            {
                rmBound *= forbiddenStates;
            }
        }
        bool wide = k > MaxPackedDigits;
        bool intKeys = !wide && k <= 16 && ((double)rmBound * (double)radix * 4.0 < 9.0e18);

        // Each world's card states, base 3 in one long. 3^40 > 2^63, so from 40 report cards
        // on the code would overflow (distinct states merging into one class, and negative
        // codes decoding to digit 255: IndexOutOfRange in ComputeClassLikeCore, seed 101032).
        // Wide cases keep each world's digits instead and key classes by them.
        long[] codes = new long[n];
        byte[]? flatDigits = wide ? new byte[(long)n * k] : null;
        for (int c = 0; c < k; c++)
        {
            int cOff = c * n;
            unchecked
            {
                for (int i = 0; i < n; i++)
                {
                    long digit = flatTables[cOff + i] == 1
                        ? 0L
                        : (flatValids[cOff + i] == 1 ? 1L : 2L);
                    if (wide)
                    {
                        flatDigits![(long)i * k + c] = (byte)digit;
                        codes[i] = codes[i] * 1000003L + digit + 1L;   // a hash only; classes compare digits
                    }
                    else
                    {
                        codes[i] = codes[i] * 3L + digit;
                    }
                }
            }
        }

        long[] rms;
        if (!isLive)
        {
            rms = new long[n];
            for (int i = 0; i < n; i++)
            {
                rms[i] = i;
            }
        }
        else if (rolesOn || markedMask != 0)
        {
            rms = RoleConstraintsKernel.CoarseMasks(nPeople, worlds, markedMask, mediums);
        }
        else if (hasCurse)
        {
            rms = new long[n];
            long np1 = nPeople + 1L;
            for (int i = 0; i < n; i++)
            {
                var w = new WorldEntry(worlds[i]);
                rms[i] = evilBits[i] * np1 + w.ConvertedOrMinusOne + 1L;
            }
        }
        else
        {
            rms = evilBits;
        }

        bool rmsOwned = !ReferenceEquals(rms, evilBits);
        if (unrequitedMask != 0 && isLive)
        {
            // The movement factor reads who holds Unrequited (LiveActivityKernel.UnrequitedHolder):
            // only Unrequited worlds whose holder's movement profile differs from good split.
            long np1 = nPeople + 1L;
            if (!rmsOwned)
            {
                rms = (long[])rms.Clone();
                rmsOwned = true;
            }
            for (int i = 0; i < n; i++)
            {
                var w = new WorldEntry(worlds[i]);
                long h = w.EffectiveModifier == WorldEntry.ModUnrequited && (w.Holders & unrequitedMask) != 0
                    ? System.Numerics.BitOperations.TrailingZeroCount((uint)w.Holders) + 1L : 0L;
                rms[i] = rms[i] * np1 + h;
            }
        }

        if (hasForbidden)
        {
            // Impossible pairs for unclaimed holders: pure 1-bit kill state so live worlds
            // never split on forbidden_burdens claimants or global Marked.
            if (!rmsOwned)
            {
                rms = (long[])rms.Clone();
                rmsOwned = true;
            }
            for (int i = 0; i < n; i++)
            {
                long hit = RoleConstraintsKernel.HasForbiddenPair(
                    new WorldEntry(worlds[i]), forbiddenSpecs, isLive, false, hasCurse, curseFrom, curseUntil) ? 1L : 0L;
                long state = hit;
                if (bgSpecs != null)
                {
                    long bgHit = RoleConstraintsKernel.HasForbiddenPair(
                        new WorldEntry(worlds[i]), bgSpecs, isLive, false, hasCurse, curseFrom, curseUntil) ? 1L : 0L;
                    state += bgHit * 2L;
                }
                // A world a claim already rules out weighs nothing either way: no split needed.
                if (toldSpecs != null && hit == 0L && RoleConstraintsKernel.HasForbiddenPair(
                        new WorldEntry(worlds[i]), toldSpecs, isLive, false, hasCurse, curseFrom, curseUntil))
                {
                    state += forbiddenStates / 2L;
                }
                rms[i] = rms[i] * forbiddenStates + state;
            }
        }

        int mTests = testTargetSpecs.Length / 2;
        int initCap = Math.Min(Math.Max(n / 8, 64), 4096);
        var teamList = new List<int>(initCap);
        var groupList = new List<int>(initCap);
        var repList = new List<int>(initCap);
        var countList = new List<double>(initCap);
        var premList = new List<byte>(initCap);
        var isDeadList = new List<byte>(initCap);
        var statesList = new List<byte>(initCap * Math.Max(k, 1));
        var testHoldList = new List<byte>(initCap * Math.Max(mTests, 1));
        int[] classOf = new int[n];
        byte[] digits = new byte[k];

        var groupBitsList = plainBits ? null : new List<int>(64);
        var groupIndex = plainBits ? null : new Dictionary<int, int>(64);

        if (intKeys)
        {
            var indexLong = new Dictionary<long, int>(initCap);
            for (int i = 0; i < n; i++)
            {
                long code = codes[i];
                long rm = rms[i];
                long ck = ((rm * radix + code) * 2L + premise[i]) * 2L + dead[i];
                if (!indexLong.TryGetValue(ck, out int cId))
                {
                    cId = AppendNewClass(
                        i,
                        code,
                        k,
                        nPeople,
                        worlds,
                        teamOf,
                        plainBits,
                        conclEpochConvEvil,
                        premise,
                        dead,
                        mTests,
                        testTargetSpecs,
                        digits,
                        teamList,
                        groupList,
                        groupBitsList,
                        groupIndex,
                        repList,
                        countList,
                        premList,
                        isDeadList,
                        testHoldList,
                        statesList,
                        flatDigits);
                    indexLong[ck] = cId;
                }
                countList[cId] += 1.0;
                classOf[i] = cId;
            }
        }
        else
        {
            var indexTuple = new Dictionary<(long Rm, long Code, byte Prem, byte Dead), int>(initCap);
            // Wide cases: the code is a hash, so a hit must also match the class's digits;
            // a mismatch (hash collision) goes to an overflow list keyed the same way.
            var collide = wide ? new Dictionary<(long Rm, long Code, byte Prem, byte Dead), List<int>>() : null;
            for (int i = 0; i < n; i++)
            {
                long code = codes[i];
                long rm = rms[i];
                var ck = (rm, code, premise[i], dead[i]);
                bool found = indexTuple.TryGetValue(ck, out int cId);
                if (found && wide && !SameDigits(flatDigits!, k, i, repList[cId]))
                {
                    found = false;
                    if (collide!.TryGetValue(ck, out var alts))
                    {
                        foreach (int alt in alts)
                        {
                            if (SameDigits(flatDigits!, k, i, repList[alt]))
                            {
                                cId = alt;
                                found = true;
                                break;
                            }
                        }
                    }
                    if (!found)
                    {
                        cId = AppendNewClass(
                            i, code, k, nPeople, worlds, teamOf, plainBits, conclEpochConvEvil, premise, dead,
                            mTests, testTargetSpecs, digits, teamList, groupList, groupBitsList, groupIndex,
                            repList, countList, premList, isDeadList, testHoldList, statesList, flatDigits);
                        if (!collide.TryGetValue(ck, out var list))
                        {
                            list = new List<int>(2);
                            collide[ck] = list;
                        }
                        list.Add(cId);
                        found = true;
                    }
                }
                if (!found)
                {
                    cId = AppendNewClass(
                        i,
                        code,
                        k,
                        nPeople,
                        worlds,
                        teamOf,
                        plainBits,
                        conclEpochConvEvil,
                        premise,
                        dead,
                        mTests,
                        testTargetSpecs,
                        digits,
                        teamList,
                        groupList,
                        groupBitsList,
                        groupIndex,
                        repList,
                        countList,
                        premList,
                        isDeadList,
                        testHoldList,
                        statesList,
                        flatDigits);
                    indexTuple[ck] = cId;
                }
                countList[cId] += 1.0;
                classOf[i] = cId;
            }
        }

        int[] repArr = repList.ToArray();
        double[] move = ComputeClassMovementScores(worlds, repArr, moveFactorSpecs, moveFactorDoubles);

        int[] finalGroupBits = plainBits ? ixTeams : groupBitsList!.ToArray();
        double[] qCopy = new double[q.Length];
        Array.Copy(q, qCopy, q.Length);
        byte[] qDynCopy = new byte[qDyn.Length];
        Array.Copy(qDyn, qDynCopy, qDyn.Length);

        var entry = new CompiledCaseEntry(
            universeHandle,
            nPeople,
            k,
            teamList.ToArray(),
            groupList.ToArray(),
            finalGroupBits,
            repArr,
            countList.ToArray(),
            premList.ToArray(),
            isDeadList.ToArray(),
            statesList.ToArray(),
            classOf,
            testHoldList.ToArray(),
            mTests,
            move,
            movementOk,
            qCopy,
            qDynCopy);

        return SolverContext.RegisterCompiledCase(entry);
    }

    private static bool SameDigits(byte[] flat, int k, int a, int b)
    {
        long oa = (long)a * k;
        long ob = (long)b * k;
        for (int c = 0; c < k; c++)
        {
            if (flat[oa + c] != flat[ob + c])
            {
                return false;
            }
        }
        return true;
    }

    private static int AppendNewClass(
        int i,
        long code,
        int k,
        int nPeople,
        long[] worlds,
        int[] teamOf,
        bool plainBits,
        bool conclEpochConvEvil,
        byte[] premise,
        byte[] dead,
        int mTests,
        int[] testTargetSpecs,
        byte[] digits,
        List<int> teamList,
        List<int> groupList,
        List<int>? groupBitsList,
        Dictionary<int, int>? groupIndex,
        List<int> repList,
        List<double> countList,
        List<byte> premList,
        List<byte> isDeadList,
        List<byte> testHoldList,
        List<byte> statesList,
        byte[]? flatDigits = null)
    {
        int cId = teamList.Count;
        teamList.Add(teamOf[i]);
        var w = new WorldEntry(worlds[i]);

        if (plainBits)
        {
            groupList.Add(teamOf[i]);
        }
        else
        {
            int bits = 0;
            for (int j = 0; j < nPeople; j++)
            {
                if (SolverKernel.EvilIndex(w, j, conclEpochConvEvil))
                {
                    bits |= (1 << j);
                }
            }
            if (!groupIndex!.TryGetValue(bits, out int gId))
            {
                gId = groupBitsList!.Count;
                groupIndex[bits] = gId;
                groupBitsList.Add(bits);
            }
            groupList.Add(gId);
        }

        repList.Add(i);
        countList.Add(0.0);
        premList.Add(premise[i]);
        isDeadList.Add(dead[i]);

        for (int f = 0; f < mTests; f++)
        {
            int tIdx = testTargetSpecs[f * 2];
            bool tConv = testTargetSpecs[f * 2 + 1] != 0;
            testHoldList.Add((tIdx >= 0 && SolverKernel.EvilIndex(w, tIdx, tConv)) ? (byte)1 : (byte)0);
        }

        if (flatDigits != null)
        {
            Array.Copy(flatDigits, (long)i * k, digits, 0, k);
        }
        else
        {
            long tmp = code;
            for (int c = k - 1; c >= 0; c--)
            {
                digits[c] = (byte)(tmp % 3L);
                tmp /= 3L;
            }
        }
        for (int c = 0; c < k; c++)
        {
            statesList.Add(digits[c]);
        }

        return cId;
    }


    private static double[] ComputeClassMovementScores(
        long[] worlds,
        int[] rep,
        int[] moveFactorSpecs,
        double[] moveFactorDoubles)
    {
        int nc = rep.Length;
        double[] outBuf = new double[nc];
        Array.Fill(outBuf, 1.0);
        int nFactors = moveFactorSpecs.Length / 5;
        if (nc == 0 || nFactors == 0)
        {
            return outBuf;
        }

        for (int f = 0; f < nFactors; f++)
        {
            int off = f * 5;
            int kind = moveFactorSpecs[off];
            // Who passed this reading on, if it was only ever heard second-hand: where they're all evil it was
            // made up and says nothing (Michael, Dec 23; Codex on #1376).
            int passedOn = moveFactorSpecs[off + 4];
            if (kind == 0)
            {
                int handle = moveFactorSpecs[off + 1];
                for (int c = 0; c < nc; c++)
                {
                    outBuf[c] *= LiveActivityKernel.ScoreWorld(worlds[rep[c]], handle);
                }
                continue;
            }

            if (kind == 2)
            {
                int packedFlags = moveFactorSpecs[off + 1];
                int srcIdx = packedFlags & 0xFFFF;
                int level = (packedFlags >> 16) & 3;
                bool augConvEvil = ((packedFlags >> 18) & 1) != 0;
                bool augIsLive = ((packedFlags >> 19) & 1) != 0;
                double[] blob = SolverContext.GetPresenceWeights(moveFactorSpecs[off + 2]);
                double pRef = moveFactorDoubles[f * 2];
                double defaultErr = moveFactorDoubles[f * 2 + 1];
                double zeroMult = (defaultErr * 0.5) / ((1.0 - defaultErr) + defaultErr * 0.5);

                for (int c = 0; c < nc; c++)
                {
                    long wRaw = worlds[rep[c]];
                    var w = new WorldEntry(wRaw);
                    if (RoleConstraintsKernel.PassersEvil(passedOn, w.Evil, w.HasConverted ? w.ConvertedRaw : -1))
                    {
                        continue;
                    }
                    if (SolverKernel.EvilIndex(w, srcIdx, augConvEvil) || (augIsLive && !WorldDomainKernel.Healthy(wRaw, srcIdx)))
                    {
                        continue;
                    }
                    double pOut = AugurWorldProb(blob, srcIdx, w.DemonOrMinusOne, w.Evil, w.Marked, level);
                    double mult = pOut <= 0.0
                        ? zeroMult
                        : ((1.0 - defaultErr) * (pOut / pRef) + defaultErr);
                    outBuf[c] *= mult;
                }
                continue;
            }

            if (kind == 3)
            {
                // The Psychologist's pair (case_eval_classes.gd _psych_factors; Michael, Dec 12):
                // in a world where it reads soundly, 1 - tA * tB, weighed against p_ref like the
                // Augur's reading; an evil or broken Psychologist's pair says nothing.
                int packedP = moveFactorSpecs[off + 1];
                int pSrc = packedP & 0xFF;
                int pA = (packedP >> 8) & 0xFF;
                int pB = (packedP >> 16) & 0xFF;
                bool pConvEvil = ((packedP >> 24) & 1) != 0;
                bool pIsLive = ((packedP >> 25) & 1) != 0;
                double pRefP = moveFactorDoubles[f * 2];
                double untrusted = (moveFactorSpecs[off + 2] & 0xFFFFF) / 1000000.0;
                int pRelay = ((moveFactorSpecs[off + 2] >> 20) & 0xFF) - 1;
                bool aConv = ((packedP >> 26) & 1) != 0;
                bool bConv = ((packedP >> 27) & 1) != 0;
                bool relayConv = ((packedP >> 28) & 1) != 0;
                double errP = moveFactorDoubles[f * 2 + 1];
                int brokenPacked = moveFactorSpecs[off + 3];
                double brokenA = (brokenPacked & 0xFFFF) / 10000.0;  // A's fail chance as good
                double brokenB = ((brokenPacked >> 16) & 0xFFFF) / 10000.0;
                for (int c = 0; c < nc; c++)
                {
                    long wRaw = worlds[rep[c]];
                    var w = new WorldEntry(wRaw);
                    if (RoleConstraintsKernel.PassersEvil(passedOn, w.Evil, w.HasConverted ? w.ConvertedRaw : -1))
                    {
                        continue;
                    }
                    if (SolverKernel.EvilIndex(w, pSrc, pConvEvil) || (pIsLive && !WorldDomainKernel.Healthy(wRaw, pSrc)))
                    {
                        continue;
                    }
                    // A relaying Medium evil or broken at the relay may have made it up (Codex on #961).
                    if (pRelay >= 0 && (SolverKernel.EvilIndex(w, pRelay, relayConv) || (pIsLive && !WorldDomainKernel.Healthy(wRaw, pRelay))))
                    {
                        continue;
                    }
                    double tA = PsychStatementTrue(w, pA, aConv, untrusted, brokenA);
                    double tB = PsychStatementTrue(w, pB, bConv, untrusted, brokenB);
                    double pOut = 1.0 - tA * tB;
                    outBuf[c] *= (1.0 - errP) * (pOut / pRefP) + errP;
                }
                continue;
            }

            int handleOrTarget = moveFactorSpecs[off + 1];
            bool convEvil = moveFactorSpecs[off + 2] != 0;
            bool isMm = moveFactorSpecs[off + 3] != 0;
            if (handleOrTarget < 0)
            {
                continue;
            }
            double ratio = SolverBridge.GodotPow(2.0, moveFactorDoubles[f * 2]);
            double markedRatio = moveFactorDoubles[f * 2 + 1];
            for (int c = 0; c < nc; c++)
            {
                var w = new WorldEntry(worlds[rep[c]]);
                if (SolverKernel.EvilIndex(w, handleOrTarget, convEvil))
                {
                    outBuf[c] *= ratio;
                }
                else if (isMm && w.Marked == handleOrTarget)
                {
                    outBuf[c] *= markedRatio;
                }
            }
        }
        return outBuf;
    }

    /// <summary>
    /// Flat int[] accessor for CompiledCaseEntry:
    ///   [nc, nWorlds, nGroupBits, team[0..nc-1], rep[0..nc-1], group[0..nc-1], groupBits[0..G-1], classOf[0..N-1]]
    /// </summary>
    public static int[] GetCompiledCaseInts(int ccHandle)
    {
        var e = SolverContext.GetCompiledCase(ccHandle)!;
        int nc = e.Team.Length;
        int nW = e.ClassOf.Length;
        int nG = e.GroupBits.Length;
        int[] outBuf = new int[3 + 3 * nc + nG + nW];
        outBuf[0] = nc;
        outBuf[1] = nW;
        outBuf[2] = nG;
        int p = 3;
        Array.Copy(e.Team, 0, outBuf, p, nc); p += nc;
        Array.Copy(e.Rep, 0, outBuf, p, nc); p += nc;
        Array.Copy(e.Group, 0, outBuf, p, nc); p += nc;
        Array.Copy(e.GroupBits, 0, outBuf, p, nG); p += nG;
        Array.Copy(e.ClassOf, 0, outBuf, p, nW);
        return outBuf;
    }

    /// <summary>
    /// Flat byte[] accessor for CompiledCaseEntry:
    ///   [premise[0..nc-1], dead[0..nc-1], states[0..nc*k-1], testHold[0..nc*m-1]]
    /// </summary>
    public static byte[] GetCompiledCaseBytes(int ccHandle)
    {
        var e = SolverContext.GetCompiledCase(ccHandle)!;
        int nc = e.Premise.Length;
        int sLen = e.States.Length;
        int tLen = e.TestHold.Length;
        byte[] outBuf = new byte[2 * nc + sLen + tLen];
        int p = 0;
        Array.Copy(e.Premise, 0, outBuf, p, nc); p += nc;
        Array.Copy(e.Dead, 0, outBuf, p, nc); p += nc;
        if (sLen > 0)
        {
            Array.Copy(e.States, 0, outBuf, p, sLen);
            p += sLen;
        }
        if (tLen > 0)
        {
            Array.Copy(e.TestHold, 0, outBuf, p, tLen);
        }
        return outBuf;
    }

    /// <summary>
    /// Flat double[] accessor for CompiledCaseEntry:
    ///   [count[0..nc-1], move[0..nc-1]]
    /// </summary>
    public static double[] GetCompiledCaseDoubles(int ccHandle)
    {
        var e = SolverContext.GetCompiledCase(ccHandle)!;
        int nc = e.Count.Length;
        double[] outBuf = new double[2 * nc];
        Array.Copy(e.Count, 0, outBuf, 0, nc);
        Array.Copy(e.Move, 0, outBuf, nc, nc);
        return outBuf;
    }

    private sealed class ByteArrayComparer : IEqualityComparer<byte[]>
    {
        public static readonly ByteArrayComparer Instance = new();

        public bool Equals(byte[]? x, byte[]? y)
        {
            if (ReferenceEquals(x, y))
            {
                return true;
            }
            if (x == null || y == null || x.Length != y.Length)
            {
                return false;
            }
            for (int i = 0; i < x.Length; i++)
            {
                if (x[i] != y[i])
                {
                    return false;
                }
            }
            return true;
        }

        public int GetHashCode(byte[] obj)
        {
            var hc = new HashCode();
            hc.AddBytes(obj);
            return hc.ToHashCode();
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool OwnBurdenOk(WorldEntry w, int me, int knownMod, int hiddenMask)
    {
        int mine = w.Marked == me
            ? WorldEntry.ModMarked
            : (((w.Holders & (1 << me)) != 0) ? w.EffectiveModifier : -1);
        return mine == knownMod || (knownMod < 0 && mine >= 0 && (hiddenMask & (1 << mine)) != 0);
    }

    /// <summary>
    /// 1:1 port of CaseEval._own_counts, plus optional per-listener own-burden world filtering
    /// so CompiledCaseEntry stays shared across listeners.
    /// Populates sparse own-reading states in exact first-appearance order; worlds ruled out
    /// by ownBurdenMe get of[i] = -1 and are excluded from counts (and expandedPost).
    /// </summary>
    /// <summary>
    /// Whether the listener `me` is the world's Delusional holder (not Marked: one burden a person).
    /// </summary>
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool ListenerDeluded(WorldEntry w, int me) =>
        w.Marked != me && w.EffectiveModifier == WorldEntry.ModDelusional && (w.Holders & (1 << me)) != 0;

    /// <summary>
    /// The weight on the listener's own Delusional-holder worlds that sets its chance of being the
    /// Delusional, before any evidence, to `prior` (Tuning.Workshop.OWN_DELUSION_PRIOR; shared
    /// Delusion doubt, Michael, Nov 22): over the worlds its own-burden knowledge allows with it
    /// good, odds(prior) over the worlds' own odds. 1 when it holds in none or every one of them,
    /// or when prior is negative (no reweight); 0 for a listener that can't be Delusional.
    /// </summary>
    public static double OwnDelusionWeight(long[] worlds, int me, int knownMod, int hiddenMask, double prior)
    {
        if (prior < 0.0 || me < 0)
        {
            return 1.0;
        }
        long good = 0, held = 0;
        for (int i = 0; i < worlds.Length; i++)
        {
            var w = new WorldEntry(worlds[i]);
            if ((w.Evil & (1 << me)) != 0 || !OwnBurdenOk(w, me, knownMod, hiddenMask))
            {
                continue;
            }
            good++;
            if (ListenerDeluded(w, me))
            {
                held++;
            }
        }
        if (held == 0 || held == good)
        {
            return 1.0;
        }
        if (prior <= 0.0)
        {
            return 0.0;
        }
        double s = (double)held / good;
        return (prior / (1.0 - prior)) * ((1.0 - s) / s);
    }

    public static (int Ns, int[] Of, byte[] FlatCodes, double[] Counts) CompileOwnCounts(
        int ccHandle,
        int[] fallbackClassOf,
        int nc,
        int kOwn,
        byte[] flatTables,
        byte[] flatValids,
        int universeHandle,
        long[] fallbackWorlds,
        int ownBurdenMe,
        int ownBurdenMod,
        int ownBurdenHiddenMask) =>
        CompileOwnCountsWeighted(ccHandle, fallbackClassOf, nc, kOwn, flatTables, flatValids,
            universeHandle, fallbackWorlds, ownBurdenMe, ownBurdenMod, ownBurdenHiddenMask, -1.0, out _);

    /// <summary>
    /// CompileOwnCounts with the listener's own Delusion prior (OwnDelusionWeight): states split by
    /// whether the listener is the world's Delusional holder, so each class-state cell is one or
    /// the other, and stateWeights[o] carries the weight (1 elsewhere). CaseEval multiplies it into
    /// the state's own likelihood, on both sides of the case. A negative prior leaves the worlds as
    /// the deal gives them (stateWeights all 1, no split).
    /// </summary>
    public static (int Ns, int[] Of, byte[] FlatCodes, double[] Counts) CompileOwnCountsWeighted(
        int ccHandle,
        int[] fallbackClassOf,
        int nc,
        int kOwn,
        byte[] flatTables,
        byte[] flatValids,
        int universeHandle,
        long[] fallbackWorlds,
        int ownBurdenMe,
        int ownBurdenMod,
        int ownBurdenHiddenMask,
        double ownDelusionPrior,
        out double[] stateWeights)
    {
        var cc = SolverContext.GetCompiledCase(ccHandle);
        int[] classOf = cc != null ? cc.ClassOf : fallbackClassOf;
        int actualNc = cc != null ? cc.Team.Length : nc;
        int n = classOf.Length;

        long[]? worlds = ownBurdenMe >= 0
            ? SolverContext.ResolveWorlds(universeHandle >= 0 ? universeHandle : (cc?.UniverseHandle ?? -1), Array.Empty<int>(), fallbackWorlds)
            : null;
        double dWeight = worlds != null
            ? OwnDelusionWeight(worlds, ownBurdenMe, ownBurdenMod, ownBurdenHiddenMask, ownDelusionPrior)
            : 1.0;
        // Split the states by the listener's own Delusion only where it carries a weight.
        bool split = dWeight != 1.0;

        int[] of = new int[n];
        var codesList = new List<byte[]>(16);
        var deludedList = new List<bool>(16);
        // States keyed by the own cards' digits (base 3) and, when split, the Delusion flag.
        var packedIdx = new Dictionary<long, int>(32);
        var bytesIdx = new Dictionary<byte[], int>(32, ByteArrayComparer.Instance);
        bool packedKeys = kOwn <= 38;
        int keyLen = kOwn + (split ? 1 : 0);
        for (int i = 0; i < n; i++)
        {
            WorldEntry w = worlds != null ? new WorldEntry(worlds[i]) : default;
            if (worlds != null && !OwnBurdenOk(w, ownBurdenMe, ownBurdenMod, ownBurdenHiddenMask))
            {
                of[i] = -1;
                continue;
            }
            bool deluded = split && ListenerDeluded(w, ownBurdenMe);
            int sIdx;
            if (packedKeys)
            {
                long packed = 0L;
                for (int c = 0; c < kOwn; c++)
                {
                    int off = c * n + i;
                    long d = flatTables[off] == 1 ? 0L : (flatValids[off] == 1 ? 1L : 2L);
                    packed = packed * 3L + d;
                }
                if (split)
                {
                    packed = packed * 2L + (deluded ? 1L : 0L);
                }
                if (!packedIdx.TryGetValue(packed, out sIdx))
                {
                    byte[] code = new byte[kOwn];
                    for (int c = 0; c < kOwn; c++)
                    {
                        int off = c * n + i;
                        code[c] = flatTables[off] == 1 ? (byte)0 : (flatValids[off] == 1 ? (byte)1 : (byte)2);
                    }
                    sIdx = codesList.Count;
                    packedIdx[packed] = sIdx;
                    codesList.Add(code);
                    deludedList.Add(deluded);
                }
            }
            else
            {
                byte[] key = new byte[keyLen];
                for (int c = 0; c < kOwn; c++)
                {
                    int off = c * n + i;
                    key[c] = flatTables[off] == 1 ? (byte)0 : (flatValids[off] == 1 ? (byte)1 : (byte)2);
                }
                if (split)
                {
                    key[kOwn] = deluded ? (byte)1 : (byte)0;
                }
                if (!bytesIdx.TryGetValue(key, out sIdx))
                {
                    byte[] code = new byte[kOwn];
                    Array.Copy(key, code, kOwn);
                    sIdx = codesList.Count;
                    bytesIdx[key] = sIdx;
                    codesList.Add(code);
                    deludedList.Add(deluded);
                }
            }
            of[i] = sIdx;
        }

        if (codesList.Count == 0)
        {
            codesList.Add(new byte[kOwn]);
            deludedList.Add(false);
        }

        int ns = codesList.Count;
        double[] counts = new double[actualNc * ns];
        for (int i = 0; i < n; i++)
        {
            int o = of[i];
            if (o >= 0)
            {
                counts[classOf[i] * ns + o] += 1.0;
            }
        }

        byte[] flatCodes = new byte[ns * kOwn];
        stateWeights = new double[ns];
        for (int s = 0; s < ns; s++)
        {
            if (kOwn > 0)
            {
                Array.Copy(codesList[s], 0, flatCodes, s * kOwn, kOwn);
            }
            stateWeights[s] = deludedList[s] ? dWeight : 1.0;
        }

        return (ns, of, flatCodes, counts);
    }

    public static double[] ComputeTeamPrior(
        int universeHandle,
        long[] fallbackWorlds,
        bool currentEpochConvEvil,
        double[] rawSusp,
        double[] npcTrust,
        int goodMask,
        double priorK)
    {
        var (teams, _) = GetOrComputeTeamIndex(universeHandle, fallbackWorlds, currentEpochConvEvil);
        int nPeople = rawSusp.Length;
        double[] odds = new double[nPeople];

        for (int j = 0; j < nPeople; j++)
        {
            double raw = rawSusp[j];
            double sv = GodotClamp(raw, 0.02, 0.98);
            double trust = npcTrust[j];
            double baseVal = priorK < 0.0
                ? (sv / (1.0 - sv))
                : SolverBridge.GodotExp(priorK * GodotClamp(raw, 0.0, 1.5));
            odds[j] = baseVal * SolverBridge.GodotPow(2.0, -2.0 * (GodotClamp(trust, 0.0, 1.0) - 0.5));
        }

        double[] teamPrior = new double[teams.Length];
        for (int t = 0; t < teams.Length; t++)
        {
            int evil = teams[t];
            if ((evil & goodMask) != 0)
            {
                teamPrior[t] = 0.0;
                continue;
            }
            double v = 1.0;
            for (int j = 0; j < nPeople; j++)
            {
                if ((evil & (1 << j)) != 0)
                {
                    v *= odds[j];
                }
            }
            teamPrior[t] = v;
        }
        return teamPrior;
    }

    public static double[] ComputeClassLike(
        int ccHandle,
        int ncFallback,
        int kFallback,
        byte[] fallbackStates,
        byte[] fallbackDead,
        double[] fallbackQ,
        double[] errs,
        int skip)
    {
        var cc = SolverContext.GetCompiledCase(ccHandle);
        if (cc != null)
        {
            return ComputeClassLikeCore(cc.Team.Length, cc.K, cc.States, cc.Dead, cc.Q, errs, skip);
        }
        return ComputeClassLikeCore(ncFallback, kFallback, fallbackStates, fallbackDead, fallbackQ, errs, skip);
    }

    private static double[] ComputeClassLikeCore(
        int nc,
        int k,
        byte[] states,
        byte[] dead,
        double[] q,
        double[] errs,
        int skip)
    {
        double[] like = new double[nc];
        double[] f = new double[3 * k];
        for (int c = 0; c < k; c++)
        {
            for (int st = 0; st < 3; st++)
            {
                f[3 * c + st] = (c == skip) ? 1.0 : Factor(st, errs[c], q[c]);
            }
        }

        for (int x = 0; x < nc; x++)
        {
            if (dead[x] == 1)
            {
                like[x] = 0.0;
                continue;
            }
            double v = 1.0;
            int at = x * k;
            for (int c = 0; c < k; c++)
            {
                v *= f[3 * c + states[at + c]];
            }
            like[x] = v;
        }
        return like;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static (double Yes, double Total) ClassShare(byte[] prem, double[] w, int ns)
    {
        double yes = 0.0;
        double total = 0.0;
        for (int idx = 0; idx < w.Length; idx++)
        {
            double wk = w[idx];
            total += wk;
            if (prem[idx / ns] == 1)
            {
                yes += wk;
            }
        }
        return (yes, total);
    }

    /// <summary>
    /// 1:1 port of CaseEval.evaluate posterior marginalization pass.
    /// Returns a single flat double[] buffer containing:
    ///   [0] prior (p0)
    ///   [1] posterior (p1)
    ///   [2] lr
    ///   [3] impossibleFlag (1.0 or 0.0)
    ///   [4] consistentFlag (1.0 or 0.0)
    ///   [5] credence
    ///   [6 .. 6 + 2*nPeople - 1] (prior_j, posterior_j) for j = 0..nPeople-1
    ///   [6 + 2*nPeople .. + (k + ko) - 1] acceptance[0..k+ko-1]
    ///   [next] pivotalCount, followed by pivotal report indices (0..k-1) as doubles
    ///   [optional tail if needExpandedPost] expandedPost[0..nWorlds-1]
    /// </summary>
    public static double[] EvaluatePosterior(
        int ccHandle,
        int universeHandle,
        long[] fallbackWorlds,
        int[] evalInts,
        double[] tuningDoubles,
        double[] teamPrior,
        double[] fits,
        double[] fitsBefore,
        double[] caseErrs,
        double[] ownErrs,
        double[] ownQs,
        double[] counts,
        int[] ownOf,
        byte[] flatOwnCodes,
        double[] routeCredits,
        double[] testLog2Ratios,
        double biasFactor,
        double[] ownStateWeights,
        int[] brokenPartIndices,
        double[] brokenPartShares,
        double[] postFitsMult)
    {
        // evalInts layout (9 ints, plus optional curse knowledge masks at [9..10]):
        //  [0] ns (own states count)
        //  [1] ko (own reports count)
        //  [2] hasBias (0/1)
        //  [3] biasTargetIdx
        //  [4] biasPosCode
        //  [5] biasConvEvil (0/1)
        //  [6] computePivotal (0/1)
        //  [7] needExpandedPost (0/1)
        //  [8] fallbackNc (unused when ccHandle >= 0)
        //  [9] curseEvilMask (optional: rule out classes where world.evil matches)
        // [10] curseConvMask (optional: rule out classes where world.converted matches)
        // tuningDoubles layout (4 doubles):
        //  [0] DEFAULT_ERR
        //  [1] LR_WEAK
        //  [2] LR_MODERATE
        //  [3] LR_STRONG
        var cc = SolverContext.GetCompiledCase(ccHandle)
            ?? throw new ArgumentException($"CaseEvalKernel.EvaluatePosterior: invalid ccHandle {ccHandle}");
        int nc = cc.Team.Length;
        int k = cc.K;
        int nPeople = cc.NPeople;
        if (evalInts.Length < 9)
        {
            throw new ArgumentException($"CaseEvalKernel.EvaluatePosterior: evalInts.Length ({evalInts.Length}) < 9");
        }
        if (tuningDoubles.Length < 4)
        {
            throw new ArgumentException($"CaseEvalKernel.EvaluatePosterior: tuningDoubles.Length ({tuningDoubles.Length}) < 4");
        }
        int ns = evalInts[0];
        int ko = evalInts[1];
        int expectedNc = evalInts[8];
        if (expectedNc != nc)
        {
            throw new ArgumentException($"CaseEvalKernel.EvaluatePosterior: class count mismatch (evalInts[8]={expectedNc}, cc.Team.Length={nc})");
        }
        if (fits.Length != nc || fitsBefore.Length != nc)
        {
            throw new ArgumentException($"CaseEvalKernel.EvaluatePosterior: fits length mismatch (nc={nc}, fits={fits.Length}, fitsBefore={fitsBefore.Length})");
        }
        if (counts.Length != nc * ns || (ns > 1 && ownOf.Length != cc.ClassOf.Length))
        {
            throw new ArgumentException($"CaseEvalKernel.EvaluatePosterior: own-counts shape mismatch (nc={nc}, ns={ns}, counts={counts.Length}, ownOf={ownOf.Length}, worlds={cc.ClassOf.Length})");
        }
        if (caseErrs.Length != k || ownErrs.Length != ko || ownQs.Length != ko || flatOwnCodes.Length != ns * ko)
        {
            throw new ArgumentException($"CaseEvalKernel.EvaluatePosterior: evidence array mismatch (k={k}, caseErrs={caseErrs.Length}, ko={ko}, ns={ns}, ownErrs={ownErrs.Length}, ownQs={ownQs.Length}, flatOwnCodes={flatOwnCodes.Length})");
        }
        if (routeCredits.Length != cc.NumTests || testLog2Ratios.Length != cc.NumTests)
        {
            throw new ArgumentException($"CaseEvalKernel.EvaluatePosterior: test array mismatch (mTests={cc.NumTests}, routeCredits={routeCredits.Length}, testLog2Ratios={testLog2Ratios.Length})");
        }
        bool hasBias = evalInts[2] != 0;
        int biasTargetIdx = evalInts[3];
        int biasPosCode = evalInts[4];
        bool biasConvEvil = evalInts[5] != 0;
        bool computePivotal = evalInts[6] != 0;
        bool needExpandedPost = evalInts[7] != 0;
        int curseEvilMask = evalInts.Length > 9 ? evalInts[9] : 0;
        int curseConvMask = evalInts.Length > 10 ? evalInts[10] : 0;

        double defaultErr = tuningDoubles[0];
        double lrWeak = tuningDoubles[1];
        double lrModerate = tuningDoubles[2];
        double lrStrong = tuningDoubles[3];
        double qFloor = tuningDoubles.Length > 4 ? tuningDoubles[4] : 0.01;

        // 1. Own-state & test-factor likelihoods (needed before listener-weighted q):
        double[] ownLike = new double[ns];
        for (int o = 0; o < ns; o++)
        {
            double v = 1.0;
            int oBase = o * ko;
            // GDScript _state_like iterates c from own.size() - 1 down to 0:
            for (int c = ko - 1; c >= 0; c--)
            {
                v *= Factor(flatOwnCodes[oBase + c], ownErrs[c], ownQs[c]);
            }
            // The listener's own Delusion prior (CompileOwnCountsWeighted), on both sides.
            ownLike[o] = ownStateWeights.Length == ns ? v * ownStateWeights[o] : v;
        }

        int mTests = cc.NumTests;
        double[] testLike = new double[nc];
        Array.Fill(testLike, 1.0);
        if (mTests > 0)
        {
            byte[] tHold = cc.TestHold;
            for (int j = 0; j < mTests; j++)
            {
                double w = routeCredits[j];
                double ratio = SolverBridge.GodotPow(2.0, testLog2Ratios[j]);
                double mult = (1.0 - w) + w * ratio;
                for (int c = 0; c < nc; c++)
                {
                    if (tHold[c * mTests + j] == 1)
                    {
                        testLike[c] *= mult;
                    }
                }
            }
        }

        // 2. Listener-weighted q (Lantern's fix on #676): for table-checked reports, weigh
        //    the chance a bluff fits across the worlds the listener still holds possible
        //    (weighted by prior, fitsBefore, movement/deaths, test factors, and own readings).
        int[] team = cc.Team;
        double[] move = cc.Move;
        bool movementOk = cc.MovementOk;
        double[] effQ = new double[k];
        bool anyDyn = false;
        if (cc.QDynamic != null && cc.QDynamic.Length == k)
        {
            for (int j = 0; j < k; j++)
            {
                if (cc.QDynamic[j] != 0)
                {
                    anyDyn = true;
                    break;
                }
            }
        }
        if (anyDyn)
        {
            double[] preWeight = new double[nc];
            for (int c = 0; c < nc; c++)
            {
                if (cc.Dead[c] != 0)
                {
                    continue;
                }
                double moveC = movementOk ? move[c] : 0.0;
                double baseC = teamPrior[team[c]] * fitsBefore[c] * moveC * testLike[c];
                if (baseC <= 0.0)
                {
                    continue;
                }
                double ownW = 0.0;
                int rowBase = c * ns;
                for (int o = 0; o < ns; o++)
                {
                    ownW += counts[rowBase + o] * ownLike[o];
                }
                preWeight[c] = baseC * ownW;
            }
            for (int j = 0; j < k; j++)
            {
                if (cc.QDynamic![j] != 0)
                {
                    double wValid = 0.0;
                    double wHold = 0.0;
                    for (int c = 0; c < nc; c++)
                    {
                        byte st = cc.States[c * k + j];
                        if (st == 2)
                        {
                            continue;
                        }
                        double wc = preWeight[c];
                        wValid += wc;
                        if (st == 0)
                        {
                            wHold += wc;
                        }
                    }
                    effQ[j] = wValid > 0.0 ? GodotClamp(wHold / wValid, qFloor, 1.0) : cc.Q[j];
                }
                else
                {
                    effQ[j] = cc.Q[j];
                }
            }
        }
        else
        {
            Array.Copy(cc.Q, effQ, k);
        }

        double[] activeFits = fits;
        bool hasCurseMask = curseEvilMask != 0 || curseConvMask != 0;
        if (brokenPartIndices.Length > 0 || postFitsMult.Length == nc || hasCurseMask)
        {
            double[] adjFits = (double[])fits.Clone();
            if (brokenPartIndices.Length > 0)
            {
                int nParts = brokenPartIndices.Length;
                if (brokenPartShares.Length != nParts * nc)
                {
                    throw new ArgumentException($"CaseEvalKernel.EvaluatePosterior: brokenPartShares length mismatch (nParts={nParts}, nc={nc}, len={brokenPartShares.Length})");
                }
                byte[] stArr = cc.States;
                for (int pi = 0; pi < nParts; pi++)
                {
                    int j = brokenPartIndices[pi];
                    if (j < 0 || j >= k)
                    {
                        continue;
                    }
                    double e = GodotClamp(caseErrs[j], 1e-9, 1.0);
                    double q = GodotClamp(effQ[j], qFloor, 1.0);
                    int shOff = pi * nc;
                    for (int x = 0; x < nc; x++)
                    {
                        double sh = brokenPartShares[shOff + x];
                        if (sh <= 0.0)
                        {
                            continue;
                        }
                        byte st = stArr[x * k + j];
                        double factor = st == 0 ? ((1.0 - e) + e * q) : (st == 1 ? e * q : q);
                        adjFits[x] = GodotMax(adjFits[x] + sh * (q / GodotMax(factor, 1e-12) - 1.0), 0.0);
                    }
                }
            }
            if (postFitsMult.Length == nc)
            {
                for (int x = 0; x < nc; x++)
                {
                    adjFits[x] *= postFitsMult[x];
                }
            }
            else if (postFitsMult.Length != 0)
            {
                throw new ArgumentException($"CaseEvalKernel.EvaluatePosterior: postFitsMult length mismatch (nc={nc}, len={postFitsMult.Length})");
            }
            if (hasCurseMask)
            {
                // Replace GDScript TimeModel.evil_at per-class loop with packed bitmask check (case 58715).
                long[] curseWorlds = SolverContext.ResolveWorlds(
                    universeHandle >= 0 ? universeHandle : cc.UniverseHandle,
                    Array.Empty<int>(),
                    fallbackWorlds);
                int[] curseRep = cc.Rep;
                for (int x = 0; x < nc; x++)
                {
                    if (adjFits[x] == 0.0)
                    {
                        continue;
                    }
                    var we = new WorldEntry(curseWorlds[curseRep[x]]);
                    int conv = we.ConvertedOrMinusOne;
                    if (((we.Evil & curseEvilMask) != 0) || (conv >= 0 && ((curseConvMask & (1 << conv)) != 0)))
                    {
                        adjFits[x] = 0.0;
                    }
                }
            }
            activeFits = adjFits;
        }

        double[] caseLike = ComputeClassLikeCore(nc, k, cc.States, cc.Dead, effQ, caseErrs, -1);

        // 3. Base & posterior class-state weights:
        int totalCells = nc * ns;
        double[] baseArr = new double[totalCells];
        double[] postArr = new double[totalCells];

        for (int c = 0; c < nc; c++)
        {
            double tp = teamPrior[team[c]];
            double w0 = tp * activeFits[c];
            double fb = fitsBefore[c];
            double cl = caseLike[c];
            double moveC = movementOk ? move[c] : 0.0;
            double tl = testLike[c];
            int rowBase = c * ns;
            for (int o = 0; o < ns; o++)
            {
                int idx = rowBase + o;
                double cnt = counts[idx];
                double ol = ownLike[o];
                double b = cnt * w0 * ol;
                baseArr[idx] = cnt * tp * fb * ol;
                postArr[idx] = b * cl * moveC * tl;
            }
        }

        // 4. Optional theory bias on postArr:
        if (hasBias)
        {
            long[] worlds = SolverContext.ResolveWorlds(
                universeHandle >= 0 ? universeHandle : cc.UniverseHandle,
                Array.Empty<int>(),
                fallbackWorlds);
            int[] rep = cc.Rep;
            for (int c = 0; c < nc; c++)
            {
                var w = new WorldEntry(worlds[rep[c]]);
                if (SolverKernel.PositionHolds(w, biasTargetIdx, biasPosCode, biasConvEvil))
                {
                    int rowBase = c * ns;
                    for (int o = 0; o < ns; o++)
                    {
                        postArr[rowBase + o] *= biasFactor;
                    }
                }
            }
        }

        // 5. Premise shares, prior/posterior, LR:
        var (bYes, bTot) = ClassShare(cc.Premise, baseArr, ns);
        var (aYes, aTot) = ClassShare(cc.Premise, postArr, ns);
        double p0 = bTot > 0.0 ? (bYes / bTot) : 0.0;
        double p1 = aTot > 0.0 ? (aYes / aTot) : 0.0;
        double lr = (p0 > 0.0 && p0 < 1.0) ? (Odds(p1) / Odds(p0)) : 1.0;
        bool impossible = aTot <= 0.0;

        // 6. Per-person marginals (_people):
        int[] group = cc.Group;
        int[] groupBits = cc.GroupBits;
        int nt = groupBits.Length;
        double[] tb = new double[nt];
        double[] ta = new double[nt];
        for (int idx = 0; idx < totalCells; idx++)
        {
            int g = group[idx / ns];
            tb[g] += baseArr[idx];
            ta[g] += postArr[idx];
        }
        double sb = 0.0;
        double sa = 0.0;
        for (int t = 0; t < nt; t++)
        {
            sb += tb[t];
            sa += ta[t];
        }
        double[] pbs = new double[nPeople];
        double[] pas = new double[nPeople];
        for (int t = 0; t < nt; t++)
        {
            int evil = groupBits[t];
            int j = 0;
            while (evil != 0)
            {
                if ((evil & 1) != 0)
                {
                    pbs[j] += tb[t];
                    pas[j] += ta[t];
                }
                evil >>= 1;
                j++;
            }
        }

        // 7. Joint report consistency, acceptance & credence (_joint):
        int totalCards = k + ko;
        double[] accurate = new double[totalCards];
        for (int j = 0; j < k; j++)
        {
            double err = caseErrs[j];
            double qj = effQ[j];
            accurate[j] = (1.0 - err) / GodotMax((1.0 - err) + err * qj, 1e-12);
        }
        for (int j = 0; j < ko; j++)
        {
            double err = ownErrs[j];
            double qj = ownQs[j];
            accurate[k + j] = (1.0 - err) / GodotMax((1.0 - err) + err * qj, 1e-12);
        }

        double[] held = new double[totalCards];
        double totalPost = 0.0;
        double baseTotal = 0.0;
        double readable = 0.0;
        bool consistent = false;
        byte[] states = cc.States;
        byte[] dead = cc.Dead;

        for (int x = 0; x < totalCells; x++)
        {
            int c = x / ns;
            bool allHold = dead[c] == 0 && move[c] > 0.0 && movementOk;
            bool allValid = true;
            int stBase = c * k;
            double px = postArr[x];
            double bx = baseArr[x];

            for (int j = 0; j < k; j++)
            {
                byte st = states[stBase + j];
                if (st == 0)
                {
                    held[j] += px;
                }
                else
                {
                    allHold = false;
                }
                if (st == 2)
                {
                    allValid = false;
                }
            }

            if (ko > 0)
            {
                int oBase = (x % ns) * ko;
                for (int j = 0; j < ko; j++)
                {
                    if (flatOwnCodes[oBase + j] == 0)
                    {
                        held[k + j] += px;
                    }
                }
            }

            totalPost += px;
            baseTotal += bx;
            if (allValid)
            {
                readable += bx;
            }
            if (allHold && bx > 0.0)
            {
                consistent = true;
            }
        }

        double credence = baseTotal > 0.0 ? (readable / baseTotal) : 0.0;
        for (int j = 0; j < k; j++)
        {
            credence *= GodotMin(1.0, (1.0 - caseErrs[j]) / (1.0 - defaultErr));
        }

        // 8. Optional pivotal cards check (_pivotal, reference listener only):
        var pivList = new List<int>(k);
        if (computePivotal)
        {
            int catRank = CategoryRank(lr, lrWeak, lrModerate, lrStrong);
            if (catRank > 1)
            {
                if (k < 2)
                {
                    for (int s = 0; s < k; s++)
                    {
                        pivList.Add(s);
                    }
                }
                else
                {
                    double[] wTmp = new double[totalCells];
                    for (int skip = 0; skip < k; skip++)
                    {
                        double[] likeSkip = ComputeClassLikeCore(nc, k, states, dead, effQ, caseErrs, skip);
                        for (int idx = 0; idx < totalCells; idx++)
                        {
                            wTmp[idx] = baseArr[idx] * likeSkip[idx / ns];
                        }
                        var (sYes, sTot) = ClassShare(cc.Premise, wTmp, ns);
                        double sp1 = sTot > 0.0 ? (sYes / sTot) : 0.0;
                        double slr = (p0 > 0.0 && p0 < 1.0) ? (Odds(sp1) / Odds(p0)) : 1.0;
                        if (CategoryRank(slr, lrWeak, lrModerate, lrStrong) < catRank)
                        {
                            pivList.Add(skip);
                        }
                    }
                }
            }
        }

        // 9. Optional expanded per-world posterior weights (_expand for _theory_fit):
        int nWorlds = needExpandedPost ? cc.ClassOf.Length : 0;
        int outLen = 6 + 2 * nPeople + totalCards + 1 + pivList.Count + nWorlds;
        double[] outBuf = new double[outLen];

        int p = 0;
        outBuf[p++] = p0;
        outBuf[p++] = p1;
        outBuf[p++] = lr;
        outBuf[p++] = impossible ? 1.0 : 0.0;
        outBuf[p++] = consistent ? 1.0 : 0.0;
        outBuf[p++] = credence;

        for (int j = 0; j < nPeople; j++)
        {
            outBuf[p++] = sb > 0.0 ? (pbs[j] / sb) : 0.0;
            outBuf[p++] = sa > 0.0 ? (pas[j] / sa) : 0.0;
        }

        for (int j = 0; j < totalCards; j++)
        {
            outBuf[p++] = totalPost > 0.0 ? (held[j] / totalPost * accurate[j]) : 0.0;
        }

        outBuf[p++] = pivList.Count;
        for (int s = 0; s < pivList.Count; s++)
        {
            outBuf[p++] = pivList[s];
        }

        if (needExpandedPost)
        {
            int[] classOf = cc.ClassOf;
            bool hasOwnOf = ownOf.Length == nWorlds;
            for (int i = 0; i < nWorlds; i++)
            {
                int o = hasOwnOf ? ownOf[i] : 0;
                if (o < 0)
                {
                    outBuf[p++] = 0.0;
                    continue;
                }
                int idx = classOf[i] * ns + o;
                outBuf[p++] = counts[idx] > 0.0 ? (postArr[idx] / counts[idx]) : 0.0;
            }
        }

        return outBuf;
    }

    /// <summary>
    /// Vectorized blend + normalization for _doubted_role_fits: returns flat double[(1 + nD) * nc]
    /// holding out[0..nc-1] followed by share_d[0..nc-1] for each doubted reading d.
    /// </summary>
    public static double[] BlendDoubtedFits(
        int ccHandle,
        double[] fits,
        double allSound,
        double[] aloneBrokens,
        double[] contentPs,
        int[] rIndices,
        double[] flatAlts,
        double total)
    {
        var cc = SolverContext.GetCompiledCase(ccHandle)
            ?? throw new ArgumentException($"CaseEvalKernel.BlendDoubtedFits: invalid ccHandle {ccHandle}");
        int nc = fits.Length;
        int k = cc.K;
        int nD = aloneBrokens.Length;
        if (cc.Team.Length != nc)
        {
            throw new ArgumentException($"CaseEvalKernel.BlendDoubtedFits: fits length ({nc}) != cc nc ({cc.Team.Length})");
        }
        if (contentPs.Length != nD || rIndices.Length != nD || flatAlts.Length != nD * nc)
        {
            throw new ArgumentException($"CaseEvalKernel.BlendDoubtedFits: input length mismatch (nD={nD}, nc={nc})");
        }

        double[] result = new double[(1 + nD) * nc];
        for (int c = 0; c < nc; c++)
        {
            result[c] = allSound * fits[c];
        }

        byte[] states = cc.States;
        for (int d = 0; d < nD; d++)
        {
            double ab = aloneBrokens[d];
            double cp = contentPs[d];
            int rIdx = rIndices[d];
            int altOff = d * nc;
            int shOff = (1 + d) * nc;
            for (int c = 0; c < nc; c++)
            {
                double altC = flatAlts[altOff + c];
                double sh = ab * cp * altC;
                result[shOff + c] = sh;
                if (rIdx >= 0 && fits[c] == 0.0 && states[c * k + rIdx] == 1)
                {
                    result[c] += allSound * altC + sh;
                }
                else
                {
                    result[c] += sh;
                }
            }
        }

        if (total < 1.0 - 1e-12 && total > 0.0)
        {
            for (int i = 0; i < result.Length; i++)
            {
                result[i] /= total;
            }
        }
        return result;
    }

    public static double[] CombineFits(
        int nc,
        int[] which,
        double[] t,
        byte[] declarations,
        double defaultErr,
        double[] rsWeights,
        double[] mcWeights,
        double[] cfWeights,
        double[] wAll,
        double[] weights)
    {
        double[] outFits = new double[nc];
        bool hasDecl = declarations.Length > 0;
        bool hasRs = rsWeights.Length > 0;
        bool hasMc = mcWeights.Length > 0;
        bool hasCf = cfWeights.Length > 0;
        bool hasWAll = wAll.Length > 0;
        bool hasWeights = weights.Length > 0;
        for (int x = 0; x < which.Length; x++)
        {
            double content = t[x];
            if (content == 0.0 && hasDecl && declarations[x] != 0)
            {
                content = defaultErr;
            }
            if (content > 0.0 && hasRs)
            {
                content *= rsWeights[x];
            }
            if (content > 0.0 && hasMc)
            {
                content *= mcWeights[x];
            }
            if (content > 0.0 && hasCf)
            {
                content *= cfWeights[x];
            }
            int cls = which[x];
            double wMult = hasWAll ? wAll[cls] : (hasWeights ? weights[x] : 1.0);
            outFits[cls] = content * wMult;
        }
        return outFits;
    }

    /// <summary>
    /// Class indices where the suspect (identified by <paramref name="bit"/>) is good (evil &amp; bit == 0).
    /// Used by CaseEval._good_liar_fits (item (a)) so role checks skip classes where the claimant is evil.
    /// </summary>
    public static int[] GoodClassesForBit(int ccRepsHandle, long[] fallbackWorlds, int bit)
    {
        long[] repWorlds = SolverContext.ResolveWorlds(ccRepsHandle, Array.Empty<int>(), fallbackWorlds);
        int n = repWorlds.Length;
        int count = 0;
        for (int c = 0; c < n; c++)
        {
            if ((new WorldEntry(repWorlds[c]).Evil & bit) == 0)
            {
                count++;
            }
        }
        int[] outIdx = new int[count];
        int p = 0;
        for (int c = 0; c < n; c++)
        {
            if ((new WorldEntry(repWorlds[c]).Evil & bit) == 0)
            {
                outIdx[p++] = c;
            }
        }
        return outIdx;
    }

    /// <summary>
    /// Clones <paramref name="fits"/> and raises each class where the claimant is good
    /// to max(fits[c], lied[c] * bluffWeight / odds) in the exact multiply-then-divide order
    /// used by GDScript (Lantern on #1800 speed follow-up, item 3). Never mutates input arrays.
    /// </summary>
    public static double[] MergeGoodLiarFits(
        int ccRepsHandle,
        long[] fallbackWorlds,
        double[] fits,
        double[] lied,
        int bit,
        double bluffWeight,
        double odds)
    {
        long[] repWorlds = SolverContext.ResolveWorlds(ccRepsHandle, Array.Empty<int>(), fallbackWorlds);
        int n = fits.Length;
        double[] dst = new double[n];
        Array.Copy(fits, dst, n);
        for (int c = 0; c < n; c++)
        {
            if ((new WorldEntry(repWorlds[c]).Evil & bit) == 0)
            {
                double cand = lied[c] * bluffWeight / odds;
                if (cand > dst[c])
                {
                    dst[c] = cand;
                }
            }
        }
        return dst;
    }
}

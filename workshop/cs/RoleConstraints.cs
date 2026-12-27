using System;
using System.Collections.Generic;
using System.Runtime.CompilerServices;

namespace Demonologist.Workshop;

/// <summary>
/// Slice C1 1:1 port of workshop/role_constraints.gd.
/// Preserves exact 64-bit coarse_mask, Hall bipartite role matching, Seer Red Herring
/// marginalization, Medium relay health/visit checks, Sexton knell, Veteran approach,
/// Martyr substitution/outcome, Revenant curse/totem, and bluff weight products.
/// </summary>
internal static class RoleConstraintsKernel
{
    // Fixed role IDs shared with workshop/role_constraints.gd packer:
    public const int RoleMedium = 0;
    public const int RoleLamplighter = 1;
    public const int RoleRevenant = 2;
    public const int RoleMartyr = 3;
    public const int RoleSexton = 4;
    public const int RoleVeteran = 5;
    public const int RoleSeer = 6;
    public const int RoleGravedigger = 7;
    public const int RoleNightwatch = 8;
    public const int RoleDemon = 9;
    public const int RoleScion = 10;
    public const int RoleCoroner = 11;
    public const int RoleRegistrar = 12;

    // Packed card stride (26 int32 slots per live card):
    public const int CardStride = 26;
    /// Slot 24: who passed on a reading heard only second-hand (low 16 bits), and which of them said it
    /// under a Revenant's curse (high 16). 0 for a reading heard from its reader (Michael, Dec 23).
    public const int SlotPassers = 24;

    /// Whether everyone who passed the reading on was evil when they said it: then it was made up, and
    /// says nothing of its reader (role_constraints.gd passers_evil).
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static bool PassersEvil(int packed, int evil, int converted)
    {
        int passers = packed & 0xFFFF;
        if (passers == 0)
        {
            return false;
        }
        int bad = converted >= 0 ? evil | ((int)((uint)packed >> 16) & (1 << converted)) : evil;
        return (passers & ~bad) == 0;
    }

    // Card kind codes (slot 0):
    public const int KindOther = 0;
    public const int KindReport = 1;
    public const int KindClaim = 2;
    public const int KindSecretClaim = 3;
    public const int KindTotem = 4;
    public const int KindEventMartyr = 5;
    public const int KindTownHall = 6;
    /// <summary>"I saw my own face": its teller, if good, met the Changeling (slot 5 holds that role).</summary>
    public const int KindOwnFace = 7;

    // Card flag bits (slot 1):
    public const int FlagQuoted = 1 << 0;
    public const int FlagInferred = 1 << 1;
    public const int FlagHasRelaySource = 1 << 2;
    public const int FlagRelayAliveAtNight = 1 << 3;
    public const int FlagMartyrEvil = 1 << 4;
    public const int FlagMartyrExecutedOk = 1 << 5;
    public const int FlagGravediggerExecOk = 1 << 6;
    public const int FlagRoleInGroup = 1 << 7;
    public const int FlagMarkedRegisters = 1 << 8;
    public const int FlagReadRoleEvil = 1 << 9;
    public const int FlagSeerYes = 1 << 10;
    // 1 << 11 was FlagSecretSleepwalker (retired, burdens rework).
    public const int FlagSextonEnvOk = 1 << 12;
    public const int FlagCoronerDeadOk = 1 << 13;
    public const int FlagCoronerRead = 1 << 14;
    public const int FlagCoronerAssigned = 1 << 15;
    /// The card's content alone (ReadingChallenges' graded test): the source's alignment,
    /// the source's claimed role and any relayer are not checked.
    public const int FlagContentOnly = 1 << 16;
    /// A reading inside a hanged Ill-Omened claimant's window (burdens prototype); header[14]
    /// holds those claimants.
    public const int FlagOmenWindow = 1 << 18;
    /// A Night Watch list naming one face twice (Michael, Dec 12): a living Changeling was out on
    /// that block that night. Slot 11 holds who may be it (alive that night, the script dealing
    /// one), slot 15 the Changeling's role id.
    public const int FlagSameFace = 1 << 17;
    /// A burden claim after a missed forced trigger (role_constraints.gd missed_forced_trigger;
    /// Michael, Nov 22): the claimant let the trigger pass unclaimed, so they don't hold it.
    public const int FlagMissedTrigger = 1 << 19;
    /// <summary>A Gainsayer's reading that a Minion (slot 18) isn't in play: from a good teller whose gift was sound, no
    /// reading that finds that Minion can be true beside it.</summary>
    public const int FlagExcludesRole = 1 << 20;
    /// <summary>A Coroner's list told whole (docs/roles/coroner.md): a gift that isn't on it never worked on the dead person,
    /// so a good, sound reader can't have read them.</summary>
    public const int FlagCoronerWhole = 1 << 21;
    /// <summary>A Chronicler's three (slot 20), one of them a Minion when the case began. Slot 11: who may have risen since
    /// (role_constraints.gd risen_since).</summary>
    public const int FlagStartTrio = 1 << 22;
    /// Slot 25: whom this reading's gift chose while they lived (CoronerList.chose), packed only when a whole list was told.
    public const int SlotChose = 25;

    // ROLE_IN_GROUP target pool codes (slot 17):
    // A KindSecretClaim card's burden (slot 19; role_constraints.gd): the world modifier code
    // plus one, 0 for none.

    public const int PoolGood = 0;
    public const int PoolMinion = 1;
    public const int PoolDemon = 2;
    public const int PoolAny = 3;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static long CoarseMask(int people, WorldEntry w, int markedMask, int mediums)
    {
        long n = people + 1L;
        long m = (markedMask != 0 && w.Marked >= 0 && (markedMask & (1 << w.Marked)) != 0)
            ? ((long)w.Marked + 1L)
            : 0L;
        long mask = (((long)w.Evil * n + (long)w.DemonOrMinusOne + 1L) * n) + m;
        if (mediums != 0)
        {
            // Which of these people hold a one-holder burden, and which burden. The low 16 bits
            // are the relayers and tellers, whose holding matters only as the Delusional; the
            // high 16 are burden and omen claimants, whose holding of any burden but Marked
            // matters (role_constraints.gd relay_mediums; Argon, Nov 21: keying every
            // teller's Unrequited or Ill-Omened split classes the role check never reads).
            int mod = w.EffectiveModifier;
            int tellers = mediums & 0xFFFF;
            int claimants = (int)((uint)mediums >> 16);
            int relevant = mod == WorldEntry.ModDelusional ? (tellers | claimants) : mod == WorldEntry.ModMarked ? 0 : claimants;
            long held = w.Holders & relevant;
            mask = (mask * (1L << people) + held) * 5L + (held != 0 ? (long)(mod + 1) : 0L);
        }
        if (w.HasConverted)
        {
            mask = mask * n + (long)w.ConvertedRaw + 1L;
        }
        return mask;
    }

    public static long[] CoarseMasks(int people, long[] packedWorlds, int markedMask, int mediums)
    {
        long[] outMasks = new long[packedWorlds.Length];
        for (int i = 0; i < packedWorlds.Length; i++)
        {
            outMasks[i] = CoarseMask(people, new WorldEntry(packedWorlds[i]), markedMask, mediums);
        }
        return outMasks;
    }

    /// Ints per impossible-pair spec: [source, relayer, stmtTick, forbiddenBits, passers].
    public const int ForbiddenStride = 5;

    /// <summary>
    /// Extracts [source, relayer, stmtTick, forbiddenBits, passers] (ForbiddenStride) for every unquoted,
    /// non-contentOnly KindClaim card with a non-zero forbidden-burden mask.
    /// </summary>
    public static int[] ExtractForbiddenSpecs(int[] cardInts, int baseCardCount)
    {
        List<int>? list = null;
        for (int c = 0; c < baseCardCount; c++)
        {
            int off = c * CardStride;
            if (cardInts[off] != KindClaim)
            {
                continue;
            }
            int flags = cardInts[off + 1];
            if ((flags & (FlagQuoted | FlagContentOnly)) != 0)
            {
                continue;
            }
            int forbidden = cardInts[off + 13];
            if (forbidden == 0)
            {
                continue;
            }
            list ??= new List<int>(16);
            list.Add(cardInts[off + 2]); // source
            list.Add((flags & FlagHasRelaySource) != 0 ? cardInts[off + 6] : -1); // relayer
            list.Add(cardInts[off + 12]); // stmtTick
            list.Add(forbidden);
            list.Add(cardInts[off + SlotPassers]);
        }
        return list != null ? list.ToArray() : Array.Empty<int>();
    }

    /// <summary>
    /// True iff any good claimant (good at claim time, not behind an evil relayer or only evil passers in play)
    /// holds a burden forbidden for their claimed role (impossible pairs; Michael, Nov 21).
    /// Pure binary kill: lets CoarseMask omit forbidden-burden claimants and global Marked splits.
    /// </summary>
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static bool HasForbiddenPair(
        WorldEntry world,
        int[] forbiddenSpecs,
        bool live,
        bool viewIsEmpty,
        bool hasCurse,
        int curseFrom,
        int curseUntil)
    {
        int evil = world.Evil;
        bool worldHasConverted = world.HasConverted;
        int worldConverted = worldHasConverted ? world.ConvertedRaw : -1;
        int count = forbiddenSpecs.Length;
        for (int i = 0; i < count; i += ForbiddenStride)
        {
            int source = forbiddenSpecs[i];
            if (source < 0)
            {
                continue;
            }
            int relayer = forbiddenSpecs[i + 1];
            if (live && relayer >= 0 && (evil & (1 << relayer)) != 0)
            {
                continue;
            }
            if (live && PassersEvil(forbiddenSpecs[i + 4], evil, worldConverted))
            {
                continue;
            }
            bool sourceEvil = (evil & (1 << source)) != 0;
            if (worldHasConverted && !viewIsEmpty && !sourceEvil && worldConverted == source && hasCurse)
            {
                int stmtTick = forbiddenSpecs[i + 2];
                sourceEvil = stmtTick >= curseFrom && stmtTick < curseUntil;
            }
            if (sourceEvil)
            {
                continue;
            }
            int held = world.Marked == source ? WorldEntry.ModMarked
                : ((world.Holders & (1 << source)) != 0 ? world.EffectiveModifier : -1);
            if (held >= 0 && (forbiddenSpecs[i + 3] & (1 << held)) != 0)
            {
                return true;
            }
        }
        return false;
    }

    /// <summary>
    /// 1:1 port of RoleConstraints._seer_rh_weight.
    /// readingInts has 4 ints per reading: [yes (0/1), pairMask, pingMask, reasonCode].
    /// reasonCode: 0 = "", 1 = "demon", 2 = "red_herring", 3 = "marked".
    /// Preserves exact ascending r_bit summation order and final division.
    /// </summary>
    /// The judge's chance a Marked person registers to a gift that checks them: as the Demon to the
    /// Seer and the Augur, as evil to the Gravedigger and Coroner (Tuning.Setup.MARKED_CHECK_CHANCE;
    /// Michael, Dec 6). Injected from sim/tuning.gd via SolverBridge.ConfigureTuning() when the
    /// bridge loads.
    private static double _markedCheckChance = double.NaN;

    public static bool IsTuningConfigured => !double.IsNaN(_markedCheckChance);

    public static double MarkedCheckChance
    {
        get
        {
            if (double.IsNaN(_markedCheckChance))
                throw new InvalidOperationException(
                    "RoleConstraintsKernel.MarkedCheckChance was read before SolverBridge.ConfigureTuning() initialized it from sim/tuning.gd.");
            return _markedCheckChance;
        }
        set
        {
            if (double.IsNaN(value) || double.IsInfinity(value))
                throw new ArgumentOutOfRangeException(nameof(value), "MarkedCheckChance must be finite.");
            _markedCheckChance = value;
        }
    }

    internal static void ClearTuningForTest() => _markedCheckChance = double.NaN;

    public static double SeerRhWeight(int candidatesMask, int demon, int marked, ReadOnlySpan<int> readingInts) =>
        SeerRhWeight(candidatesMask, demon, marked, readingInts, ReadOnlySpan<int>.Empty);

    /// demons: the Demon of each reading's night, or empty for `demon` throughout.
    public static double SeerRhWeight(int candidatesMask, int demon, int marked, ReadOnlySpan<int> readingInts, ReadOnlySpan<int> demons)
    {
        if (candidatesMask == 0)
        {
            return 0.0;
        }
        int demonBit = demon >= 0 ? (1 << demon) : 0;
        int markedBit = marked >= 0 ? (1 << marked) : 0;
        double totalWeight = 0.0;
        int nCandidates = 0;
        int pool = candidatesMask;
        int rCount = readingInts.Length / 4;

        while (pool != 0)
        {
            int rBit = pool & -pool;
            pool &= ~rBit;
            nCandidates += 1;
            double w = 1.0;

            for (int r = 0; r < rCount; r++)
            {
                int b = r * 4;
                if (r < demons.Length)
                {
                    demonBit = demons[r] >= 0 ? (1 << demons[r]) : 0;
                }
                bool yes = readingInts[b] != 0;
                int pair = readingInts[b + 1];
                if (!yes)
                {
                    if ((pair & demonBit) != 0 || (pair & rBit) != 0)
                    {
                        w = 0.0;
                        break;
                    }
                    if ((pair & markedBit) != 0)
                    {
                        w *= 1.0 - MarkedCheckChance;
                    }
                }
                else
                {
                    int ping = readingInts[b + 2];
                    int reason = readingInts[b + 3];
                    bool demonIn = (ping & demonBit) != 0;
                    bool rhIn = (ping & rBit) != 0;
                    bool markedIn = (ping & markedBit) != 0;

                    if (reason == 1) // "demon"
                    {
                        if (!demonIn)
                        {
                            w = 0.0;
                            break;
                        }
                    }
                    else if (reason == 2) // "red_herring"
                    {
                        if (!rhIn)
                        {
                            w = 0.0;
                            break;
                        }
                    }
                    else if (reason == 3) // "marked"
                    {
                        if (!markedIn)
                        {
                            w = 0.0;
                            break;
                        }
                        if (!demonIn && !rhIn)
                        {
                            w *= MarkedCheckChance;
                        }
                    }
                    else
                    {
                        if (demonIn || rhIn)
                        {
                            // w *= 1.0
                        }
                        else if (markedIn)
                        {
                            w *= MarkedCheckChance;
                        }
                        else
                        {
                            w = 0.0;
                            break;
                        }
                    }
                }
            }

            totalWeight += w;
        }

        return nCandidates > 0 ? totalWeight / (double)nCandidates : 0.0;
    }

    /// <summary>
    /// Vectorised 1:1 port of CaseEval._marked_count_weight + Solver.marked_count_weight
    /// over a class-representative universe (or subset).
    /// cardSpecs stride = 7 ints per counting card:
    ///   [0] mode: 0 = site_group (Dowser/Hearthwitch), 1 = parity_group (Magistrate / block-parity Surveyor), 2 = block_count Surveyor
    ///   [1] srcIdx: person index of card.source (-1 if unknown)
    ///   [2] flags: bit 0 (1) = srcConvEvil, bit 1 (2) = contentConvEvil, bit 2 (4) = skipDeludedSrc
    ///   [3] omenMask: bitmask of card.omen_claimants
    ///   [4] groupMask: bitmask of group/pair/block members (modes 0 and 1)
    ///   [5] targetOrSame: target count (modes 0 and 2) or want_same 0/1 (mode 1)
    ///   [6] groupSize: popcount(groupMask) (mode 1)
    /// </summary>
    public static double[] MarkedCountWeights(
        long[] packedWorlds,
        int[] cardSpecs,
        int[] blockMasks,
        double markedEvilChance) =>
        MarkedCountWeightsFiltered(packedWorlds, cardSpecs, blockMasks, markedEvilChance, null, -1, -1);

    private static double[] MarkedCountWeightsFiltered(
        long[] packedWorlds,
        int[] cardSpecs,
        int[] blockMasks,
        double markedEvilChance,
        int[]? cardIndices,
        int skipSwapCardIdx,
        int skipSelfIdx)
    {
        int uLen = packedWorlds.Length;
        double[] outWeights = new double[uLen];
        if (uLen == 0)
        {
            return outWeights;
        }
        int nCards = cardSpecs.Length / 7;
        if (nCards == 0)
        {
            Array.Fill(outWeights, 1.0);
            return outWeights;
        }
        double asGoodWeight = 1.0 - markedEvilChance;

        for (int i = 0; i < uLen; i++)
        {
            var w = new WorldEntry(packedWorlds[i]);
            int marked = w.Marked;
            if (marked < 0)
            {
                outWeights[i] = 1.0;
                continue;
            }
            int markedBit = 1 << marked;
            int evil = w.Evil;
            bool hasConv = w.HasConverted;
            int convIdx = hasConv ? w.ConvertedRaw : -1;
            int mod = w.EffectiveModifier;
            int holders = w.Holders;
            double weight = 1.0;

            for (int c = 0; c < nCards; c++)
            {
                if (skipSwapCardIdx >= 0 && cardIndices != null && c < cardIndices.Length && cardIndices[c] == skipSwapCardIdx)
                {
                    continue;
                }
                int off = c * 7;
                int mode = cardSpecs[off];
                int groupMask = cardSpecs[off + 4];
                if (mode != 2 && (groupMask & markedBit) == 0)
                {
                    continue;
                }
                int srcIdx = cardSpecs[off + 1];
                int flags = cardSpecs[off + 2];
                if (srcIdx >= 0)
                {
                    bool srcEvil = (evil & (1 << srcIdx)) != 0
                        || (hasConv && convIdx == srcIdx && SolverKernel.EvilIndex(w, convIdx, (flags & 1) != 0));
                    if (srcEvil)
                    {
                        continue;
                    }
                    // Bit 8 marks cards where Delusional is not skipped when src is the listener itself
                    // (testimony_only or non-live), matching CaseEval._pack_marked_count_specs.
                    bool skipDeluded = (flags & 4) != 0 && !(skipSelfIdx >= 0 && srcIdx == skipSelfIdx && (flags & 8) != 0);
                    if (skipDeluded && mod == WorldEntry.ModDelusional && (holders & (1 << srcIdx)) != 0)
                    {
                        continue;
                    }
                }
                int omenMask = cardSpecs[off + 3];
                if (omenMask != 0 && mod == WorldEntry.ModIllOmened && (holders & omenMask) != 0)
                {
                    continue;
                }

                int evilBits = evil;
                if (hasConv && convIdx >= 0 && SolverKernel.EvilIndex(w, convIdx, (flags & 2) != 0))
                {
                    evilBits |= (1 << convIdx);
                }
                if ((evilBits & markedBit) != 0)
                {
                    continue;
                }

                int targetOrSame = cardSpecs[off + 5];
                bool asGood;
                bool asEvil;
                if (mode == 0)
                {
                    int cntGood = System.Numerics.BitOperations.PopCount((uint)(evilBits & groupMask));
                    int cntEvil = cntGood + 1;
                    asGood = cntGood == targetOrSame;
                    asEvil = cntEvil == targetOrSame;
                }
                else if (mode == 1)
                {
                    int grpSz = cardSpecs[off + 6];
                    bool wantSame = targetOrSame != 0;
                    int cntGood = System.Numerics.BitOperations.PopCount((uint)(evilBits & groupMask));
                    int cntEvil = cntGood + 1;
                    asGood = (cntGood == 0 || cntGood == grpSz) == wantSame;
                    asEvil = (cntEvil == 0 || cntEvil == grpSz) == wantSame;
                }
                else if (mode == 3)
                {
                    // The Diviner: slot 6 holds those hanged since (SolverKernel.CrowdHeldMinion).
                    asGood = SolverKernel.CrowdHeldMinion(w, groupMask, cardSpecs[off + 6], targetOrSame != 0, false);
                    asEvil = SolverKernel.CrowdHeldMinion(w, groupMask, cardSpecs[off + 6], targetOrSame != 0, true);
                }
                else
                {
                    int cntGood = 0;
                    int cntEvil = 0;
                    int posEvil = evilBits | markedBit;
                    for (int b = 0; b < blockMasks.Length; b++)
                    {
                        int bm = blockMasks[b];
                        if ((evilBits & bm) != 0)
                        {
                            cntGood++;
                        }
                        if ((posEvil & bm) != 0)
                        {
                            cntEvil++;
                        }
                    }
                    asGood = cntGood == targetOrSame;
                    asEvil = cntEvil == targetOrSame;
                }

                if (asEvil != asGood)
                {
                    weight *= asEvil ? markedEvilChance : asGoodWeight;
                }
            }
            outWeights[i] = weight;
        }
        return outWeights;
    }

    /// <summary>
    /// Vectorised forgotten-Confessor place weight pass over packedWorlds (1:1 port of
    /// CaseEval._confessor_weight + Solver.confessor_forgot_weight).
    /// cardSpecs layout (8 ints per card):
    ///   [0] srcIdx
    ///   [1] relIdx (-1 if no relay_source)
    ///   [2] flags: bit0=testimonyOnly, bit1=convEvilAtObs, bit2=srcIsSelf, bit3=relIsSelf, bit4=hasMeetMask
    ///   [3] omenMask: bitmask of card.omen_claimants
    ///   [4] meetMask: Solver.confessor_meet_mask (when hasMeetMask)
    ///   [5] sharesOffset: start index in sharesBuf
    ///   [6] sharesLen: number of people in sharesBuf slice
    ///   [7] nLocs: C.LOCATIONS.size()
    /// </summary>
    public static double[] ConfessorForgotWeights(
        long[] packedWorlds,
        int[] cardSpecs,
        double[] sharesBuf,
        double markedEvilChance)
    {
        int uLen = packedWorlds.Length;
        double[] outWeights = new double[uLen];
        if (uLen == 0)
        {
            return outWeights;
        }
        int nCards = cardSpecs.Length / 8;
        if (nCards == 0)
        {
            Array.Fill(outWeights, 1.0);
            return outWeights;
        }

        for (int i = 0; i < uLen; i++)
        {
            var w = new WorldEntry(packedWorlds[i]);
            int evil = w.Evil;
            int marked = w.Marked;
            int markedBit = marked >= 0 ? (1 << marked) : 0;
            bool hasConv = w.HasConverted;
            int convBit = hasConv ? (1 << w.ConvertedRaw) : 0;
            int mod = w.EffectiveModifier;
            int holders = w.Holders;
            double weight = 1.0;

            for (int c = 0; c < nCards; c++)
            {
                int off = c * 8;
                int srcIdx = cardSpecs[off];
                int relIdx = cardSpecs[off + 1];
                int flags = cardSpecs[off + 2];
                bool testimonyOnly = (flags & 1) != 0;
                bool convEvilAtObs = (flags & 2) != 0;
                bool srcIsSelf = (flags & 4) != 0;
                bool relIsSelf = (flags & 8) != 0;
                bool hasMeetMask = (flags & 16) != 0;
                bool isLive = (flags & 32) != 0;
                bool convEvilAtStmt = (flags & 64) != 0;

                int evilAtObs = convEvilAtObs ? (evil | convBit) : evil;
                // 1. Solver.source_valid (world-dependent part; gift_time & observer_alive pre-checked when live && !testimonyOnly):
                if (testimonyOnly)
                {
                    int evilAtStmt = convEvilAtStmt ? (evil | convBit) : evil;
                    if (srcIdx >= 0 && (evilAtStmt & (1 << srcIdx)) != 0)
                    {
                        continue;
                    }
                }
                else
                {
                    if (srcIdx >= 0 && (evilAtObs & (1 << srcIdx)) != 0)
                    {
                        continue;
                    }
                    if (isLive && !WorldDomainKernel.Healthy(packedWorlds[i], srcIdx))
                    {
                        continue;
                    }
                }
                // 2. Delusional / Ill-Omened reader skip:
                if (srcIdx >= 0 && !srcIsSelf && mod == WorldEntry.ModDelusional && (holders & (1 << srcIdx)) != 0)
                {
                    continue;
                }
                if (mod == WorldEntry.ModIllOmened && (holders & cardSpecs[off + 3]) != 0)
                {
                    continue;
                }
                // 3. Solver._report_content for forgotten Confessor:
                if (hasMeetMask)
                {
                    int srcBit = srcIdx >= 0 ? (1 << srcIdx) : 0;
                    int cand = cardSpecs[off + 4] & ~srcBit;
                    int regMask = evilAtObs | markedBit;
                    if ((cand & regMask) == 0)
                    {
                        continue;
                    }
                }
                // 4. Medium relay check:
                if (relIdx >= 0)
                {
                    int relBit = 1 << relIdx;
                    if ((evil & relBit) != 0)
                    {
                        continue;
                    }
                    if (!relIsSelf && mod == WorldEntry.ModDelusional && (holders & relBit) != 0)
                    {
                        continue;
                    }
                }
                // 5. Solver.confessor_forgot_weight:
                int sOff = cardSpecs[off + 5];
                int sLen = cardSpecs[off + 6];
                int nLocs = cardSpecs[off + 7];
                double reg = 0.0;
                double at = 0.0;
                for (int p = 0; p < sLen; p++)
                {
                    double sh = sharesBuf[sOff + p];
                    if (sh < 0.0)
                    {
                        continue;
                    }
                    double r = (evilAtObs & (1 << p)) != 0 ? 1.0 : (p == marked ? markedEvilChance : 0.0);
                    reg += r;
                    at += r * sh;
                }
                if (reg > 0.0)
                {
                    weight *= (at / reg) * (double)nLocs;
                }
            }
            outWeights[i] = weight;
        }
        return outWeights;
    }

    public static double[] TryLookupMemo(int memoSlot, int people, long[] packedWorlds, int markedMask, int mediums)
    {
        var entry = SolverContext.GetRoleConstraintMemo(memoSlot);
        if (entry == null || !entry.Populated)
        {
            return Array.Empty<double>();
        }
        var memo = entry.Weights;
        var forbiddenSpecs = entry.ForbiddenSpecs;
        bool hasForbidden = forbiddenSpecs.Length > 0;
        int n = packedWorlds.Length;
        var outWeights = new double[n];
        for (int i = 0; i < n; i++)
        {
            var world = new WorldEntry(packedWorlds[i]);
            if (hasForbidden && HasForbiddenPair(world, forbiddenSpecs, entry.Live, entry.ViewIsEmpty, entry.HasCurse, entry.CurseFrom, entry.CurseUntil))
            {
                outWeights[i] = 0.0;
                continue;
            }
            long mask = CoarseMask(people, world, markedMask, mediums);
            if (!memo.TryGetValue(mask, out double val))
            {
                return Array.Empty<double>();
            }
            outWeights[i] = val;
        }
        return outWeights;
    }

    /// <summary>
    /// Vectorised relayed Seer Red Herring consistency pass for CaseEval._fits_over
    /// (Performance Audit Item 7, Argon). Each card spec is 4 ints:
    ///   [0] srcIdx, [1] convEvilAtStmt (0/1), [2] yesInt (0/1), [3] pairMask.
    /// </summary>
    public static double[] RelayedSeerWeights(
        long[] packedWorlds,
        int[] cardSpecs,
        int allMask,
        double defaultErr)
    {
        int uLen = packedWorlds.Length;
        double[] outWeights = new double[uLen];
        if (uLen == 0)
        {
            return outWeights;
        }
        int nCards = cardSpecs.Length / 4;
        if (nCards == 0)
        {
            Array.Fill(outWeights, 1.0);
            return outWeights;
        }

        Span<int> readingsStack = stackalloc int[128];
        List<int>? readingsOverflow = null;

        for (int i = 0; i < uLen; i++)
        {
            var w = new WorldEntry(packedWorlds[i]);
            int evil = w.Evil;
            int conv = w.ConvertedOrMinusOne;
            int convBit = conv >= 0 ? (1 << conv) : 0;
            int evilConv = evil | convBit;
            int candMask = allMask & ~evil;
            int demon = w.DemonOrMinusOne;
            int marked = w.Marked;

            int validCount = 0;
            readingsOverflow?.Clear();

            for (int c = 0; c < nCards; c++)
            {
                int off = c * 4;
                int srcIdx = cardSpecs[off];
                int evilAtStmt = cardSpecs[off + 1] != 0 ? evilConv : evil;
                if (srcIdx >= 0 && (evilAtStmt & (1 << srcIdx)) != 0)
                {
                    continue;
                }
                int yesInt = cardSpecs[off + 2];
                int pairMask = cardSpecs[off + 3];
                if (readingsOverflow == null && (validCount + 1) * 4 <= readingsStack.Length)
                {
                    int b = validCount * 4;
                    readingsStack[b] = yesInt;
                    readingsStack[b + 1] = pairMask;
                    readingsStack[b + 2] = pairMask;
                    readingsStack[b + 3] = 0;
                }
                else
                {
                    if (readingsOverflow == null)
                    {
                        readingsOverflow = new List<int>((validCount + 4) * 4);
                        for (int k = 0; k < validCount * 4; k++)
                        {
                            readingsOverflow.Add(readingsStack[k]);
                        }
                    }
                    readingsOverflow.Add(yesInt);
                    readingsOverflow.Add(pairMask);
                    readingsOverflow.Add(pairMask);
                    readingsOverflow.Add(0);
                }
                validCount++;
            }

            if (validCount == 0)
            {
                outWeights[i] = 1.0;
                continue;
            }

            ReadOnlySpan<int> readingsSpan = readingsOverflow != null
                ? System.Runtime.InteropServices.CollectionsMarshal.AsSpan(readingsOverflow)
                : readingsStack.Slice(0, validCount * 4);
            double rhW = SeerRhWeight(candMask, demon, marked, readingsSpan, ReadOnlySpan<int>.Empty);
            outWeights[i] = rhW > 0.0 ? rhW : defaultErr;
        }
        return outWeights;
    }

    public static double[] FitsWeights(
        long[] packedWorlds,
        int[] headerInts,
        int[] publicRolesInts,
        int[] forcedLampIndices,
        int[] cardInts,
        int memoSlot = -1)
    {
        int uLen = packedWorlds.Length;
        double[] outWeights = new double[uLen];
        if (uLen == 0)
        {
            return outWeights;
        }

        int peopleCount = headerInts[0];
        bool live = headerInts[1] != 0;
        bool viewIsEmpty = headerInts[2] != 0;
        bool hasCurse = headerInts[3] != 0;
        int curseFrom = headerInts[5];
        int curseUntil = headerInts[6];
        bool reuseMemo = headerInts[11] != 0;
        int markedMask = headerInts[12];
        int mediumsMask = headerInts[13];

        int baseCardCount = cardInts.Length / CardStride;
        var relayInferredSources = new List<int>(4);
        for (int c = 0; c < baseCardCount; c++)
        {
            int flags = cardInts[c * CardStride + 1];
            if ((flags & FlagHasRelaySource) != 0 && (flags & FlagQuoted) == 0)
            {
                relayInferredSources.Add(cardInts[c * CardStride + 6]);
            }
        }
        int[] relayMediumSourceIndices = relayInferredSources.Count > 0 ? relayInferredSources.ToArray() : Array.Empty<int>();
        int[] forbiddenSpecs = ExtractForbiddenSpecs(cardInts, baseCardCount);
        bool hasForbidden = forbiddenSpecs.Length > 0;

        var persistentEntry = SolverContext.GetRoleConstraintMemo(memoSlot);
        bool useMemo = reuseMemo || persistentEntry != null;
        if (!useMemo)
        {
            for (int i = 0; i < uLen; i++)
            {
                var world = new WorldEntry(packedWorlds[i]);
                if (hasForbidden && HasForbiddenPair(world, forbiddenSpecs, live, viewIsEmpty, hasCurse, curseFrom, curseUntil))
                {
                    outWeights[i] = 0.0;
                    continue;
                }
                outWeights[i] = FitsViewSingle(
                    world,
                    headerInts,
                    publicRolesInts,
                    forcedLampIndices,
                    cardInts,
                    baseCardCount,
                    relayMediumSourceIndices);
            }
            return outWeights;
        }

        if (persistentEntry != null && !persistentEntry.Populated)
        {
            persistentEntry.ForbiddenSpecs = forbiddenSpecs;
            persistentEntry.Live = live;
            persistentEntry.ViewIsEmpty = viewIsEmpty;
            persistentEntry.HasCurse = hasCurse;
            persistentEntry.CurseFrom = curseFrom;
            persistentEntry.CurseUntil = curseUntil;
            persistentEntry.Populated = true;
        }

        var memo = persistentEntry?.Weights ?? new Dictionary<long, double>(Math.Min(uLen, 256));
        for (int i = 0; i < uLen; i++)
        {
            var world = new WorldEntry(packedWorlds[i]);
            if (hasForbidden && HasForbiddenPair(world, forbiddenSpecs, live, viewIsEmpty, hasCurse, curseFrom, curseUntil))
            {
                outWeights[i] = 0.0;
                continue;
            }
            long mask = CoarseMask(peopleCount, world, markedMask, mediumsMask);
            if (!memo.TryGetValue(mask, out double w))
            {
                w = FitsViewSingle(
                    world,
                    headerInts,
                    publicRolesInts,
                    forcedLampIndices,
                    cardInts,
                    baseCardCount,
                    relayMediumSourceIndices);
                memo[mask] = w;
            }
            outWeights[i] = w;
        }
        return outWeights;
    }

    public static byte[] FitsTable(
        long[] packedWorlds,
        int[] headerInts,
        int[] publicRolesInts,
        int[] forcedLampIndices,
        int[] cardInts)
    {
        double[] weights = FitsWeights(packedWorlds, headerInts, publicRolesInts, forcedLampIndices, cardInts);
        byte[] outBytes = new byte[weights.Length];
        for (int i = 0; i < weights.Length; i++)
        {
            outBytes[i] = weights[i] > 0.0 ? (byte)1 : (byte)0;
        }
        return outBytes;
    }

    /// <summary>The Minion kinds the Maniac may still be among: a Minion killed at night was some other kind. That is told by
    /// the deaths alone, so it must not count against the town, or every card judged would count it again.</summary>
    internal static double KindsLeft(int minions, int barred, int kinds) =>
        Math.Max(kinds - System.Numerics.BitOperations.PopCount((uint)(minions & barred)), 1);

    /// <summary>The chance that whoever hunted that night lives where the attacker came from: the Demon, or one of these
    /// Minions as the Maniac, each as likely as any Minion on the script (Michael, Dec 24). `canHunt`: who was still able to.
    /// `barred`: who can't be the Maniac (KindsLeft).</summary>
    internal static double HunterFrom(int demon, int minions, int from, int canHunt, int barred, int kinds)
    {
        int able = System.Numerics.BitOperations.PopCount((uint)(minions & canHunt));
        double each = 1.0 / KindsLeft(minions, barred, kinds);
        double chance = (from & (1 << demon)) != 0 ? Math.Max(0.0, 1.0 - each * able) : 0.0;
        return chance + each * System.Numerics.BitOperations.PopCount((uint)(minions & canHunt & from));
    }

    private static double FitsViewSingle(
        WorldEntry world,
        int[] headerInts,
        int[] publicRolesInts,
        int[] forcedLampIndices,
        int[] cardInts,
        int baseCardCount,
        int[] relayMediumSourceIndices)
    {
        int peopleCount = headerInts[0];
        bool bluffs = headerInts[1] != 0;
        bool viewIsEmpty = headerInts[2] != 0;
        bool hasCurse = headerInts[3] != 0;
        int curseExecutedIdx = headerInts[4];
        int curseFrom = headerInts[5];
        int curseUntil = headerInts[6];
        int ownPersonIdx = headerInts[7];
        int ownRoleId = headerInts[8];
        bool routesAvailable = headerInts[9] != 0;
        bool routesOkay = headerInts[10] != 0;
        // The Minion roles on the script (0: unknown), for the Seer's Scion odds below.
        int scriptMinionCount = headerInts.Length > 15 ? headerInts[15] : 0;
        // People executed without triggering a Revenant curse (0 if curse fired or Revenant off-script).
        int nonCurseExecMask = headerInts.Length > 16 ? headerInts[16] : 0;
        double nonCurseRevWeight = headerInts.Length > 17 ? (headerInts[17] / 1000.0) : 1.0;
        // A Marked soul's chance of registering evil to the Archivist (Tuning.Setup.MARKED_CHECK_CHANCE;
        // the Gravedigger and Coroner read MarkedCheckChance directly), and the Archivist's chance
        // of then naming a real Minion's role (sim/roles/archivist.gd).
        double markedEvil = headerInts.Length > 18 ? (headerInts[18] / 1000.0) : 0.5;
        double archMarkedRealRole = headerInts.Length > 19 ? (headerInts[19] / 1000.0) : 0.75;

        // A reading heard only second-hand is made up where everyone who passed it on is evil: none of the
        // checks before the role assignment may read it either (Codex and Bailiff on #1376).
        int turned = world.HasConverted ? world.ConvertedRaw : -1;
        bool MadeUp(int off) => bluffs && (cardInts[off + 1] & FlagContentOnly) == 0
            && PassersEvil(cardInts[off + SlotPassers], world.Evil, turned);

        // In play a liar's reading says nothing, as in 6a: neither a Veteran's block nor a Sexton's night may rule
        // out a town where whoever told it, or the Medium who passed it on, was evil then. Before, someone sure a
        // Veteran was lying still took the lie as strong word of where the Demon lives (Michael, Dec 24).
        bool Lied(int off)
        {
            int flags = cardInts[off + 1];
            if (!bluffs || (flags & FlagContentOnly) != 0)
            {
                return false;
            }
            int medium = (flags & FlagHasRelaySource) != 0 ? cardInts[off + 6] : -1;
            if (medium >= 0 && (world.Evil & (1 << medium)) != 0)
            {
                return true;
            }
            int teller = cardInts[off + 2];
            int tick = cardInts[off + 12];
            return teller >= 0 && ((world.Evil & (1 << teller)) != 0
                || (!viewIsEmpty && turned == teller && hasCurse && tick >= curseFrom && tick < curseUntil));
        }

        // Its teller is the Delusional one, or read under a fallen omen: the reading says nothing.
        bool Broken(int off)
        {
            int flags = cardInts[off + 1];
            int teller = cardInts[off + 2];
            return bluffs && (flags & FlagContentOnly) == 0
                && ((world.EffectiveModifier == WorldEntry.ModDelusional && teller >= 0 && (world.Holders & (1 << teller)) != 0)
                    || ((flags & FlagOmenWindow) != 0 && world.EffectiveModifier == WorldEntry.ModIllOmened && (world.Holders & headerInts[14]) != 0));
        }

        // 2. Medium relay source health, alive_at_night, and duplicate visit checks (lines 144-153)
        if (relayMediumSourceIndices.Length > 0)
        {
            Span<long> visitKeys = stackalloc long[Math.Min(baseCardCount, 64)];
            Span<int> visitDays = stackalloc int[Math.Min(baseCardCount, 64)];
            Dictionary<long, int>? visitOverflow = baseCardCount > 64 ? new Dictionary<long, int>() : null;
            int visitCount = 0;

            for (int c = 0; c < baseCardCount; c++)
            {
                int off = c * CardStride;
                int flags = cardInts[off + 1];
                if ((flags & FlagHasRelaySource) == 0 || (flags & FlagQuoted) != 0 || MadeUp(off))
                {
                    continue;
                }
                int medium = cardInts[off + 6];
                // In play (bluffs), an evil relayer may have invented the relay: it is their
                // bluff, so a world with them evil isn't ruled out and the relay's checks don't
                // apply (seed 100020: the Scion Hollis bluffing Medium). Puzzles keep it hard.
                if (bluffs && medium >= 0 && (world.Evil & (1 << medium)) != 0)
                {
                    continue;
                }
                bool relayHealthy = medium >= 0 && (world.EffectiveModifier != WorldEntry.ModDelusional || (world.Holders & (1 << medium)) == 0);
                if (medium < 0 || (world.Evil & (1 << medium)) != 0 || !relayHealthy || (flags & FlagRelayAliveAtNight) == 0)
                {
                    return 0.0;
                }
                long vKey = ((long)cardInts[off + 7] << 32) | (uint)cardInts[off + 3];
                int rDay = cardInts[off + 8];
                if (visitOverflow != null)
                {
                    if (visitOverflow.TryGetValue(vKey, out int prevDay) && prevDay != rDay)
                    {
                        return 0.0;
                    }
                    visitOverflow[vKey] = rDay;
                }
                else
                {
                    bool found = false;
                    for (int v = 0; v < visitCount; v++)
                    {
                        if (visitKeys[v] == vKey)
                        {
                            if (visitDays[v] != rDay)
                            {
                                return 0.0;
                            }
                            found = true;
                            break;
                        }
                    }
                    if (!found)
                    {
                        visitKeys[visitCount] = vKey;
                        visitDays[visitCount] = rDay;
                        visitCount++;
                    }
                }
            }
        }

        // 3. Martyr executed check & Sexton knell checks (lines 155-176)
        int sextonNight = -1;
        bool sextonEnvOk = true;
        for (int c = 0; c < baseCardCount; c++)
        {
            int off = c * CardStride;
            int kind = cardInts[off];
            int flags = cardInts[off + 1];
            if (kind != KindReport || (flags & FlagQuoted) != 0)
            {
                continue;
            }
            int roleId = cardInts[off + 5];
            if (roleId == RoleSexton && !MadeUp(off) && !Lied(off))
            {
                int dataNight = cardInts[off + 10];
                if (sextonNight >= 0 && sextonNight != dataNight)
                {
                    return 0.0;
                }
                sextonNight = dataNight;
                sextonEnvOk = (flags & FlagSextonEnvOk) != 0;
            }
        }

        if (sextonNight >= 0)
        {
            if (!sextonEnvOk)
            {
                return 0.0;
            }
        }

        // 4. Veteran approach check (lines 177-186)
        int demon = world.DemonOrMinusOne;
        int ruledOut = -1;   // the Minion a sound Gainsayer says isn't in play (FlagExcludesRole)
        // What sound Chroniclers' readings leave of how the case began (FlagStartTrio): who can't have been the first Demon, since then
        // their three held no Minion, and whom today's Demon rose after, where they held one only if it was still the Scion.
        int notFirst = 0;
        int roseAfter = 0;
        bool rose = false;
        int metFace = -1;    // the Changeling, where a good soul says they met it wearing their own face
        // The whole lists told by Coroners who are good and sound here: whom each is about, and the roles on it.
        bool anyList = headerInts.Length > 21 && headerInts[21] != 0;
        Span<int> lists = stackalloc int[12];
        int listCount = 0;
        for (int c = 0; anyList && c < baseCardCount && listCount < 4; c++)
        {
            int off = c * CardStride;
            int flags = cardInts[off + 1];
            if (cardInts[off] != KindReport || (flags & (FlagCoronerWhole | FlagQuoted)) != FlagCoronerWhole || cardInts[off + 16] < 0
                || MadeUp(off) || Lied(off) || Broken(off))
            {
                continue;
            }
            lists[listCount * 3] = 1 << cardInts[off + 16];
            lists[listCount * 3 + 1] = cardInts[off + 20];
            lists[listCount * 3 + 2] = cardInts[off + 21];
            listCount++;
        }
        // The Minion kinds on a script with a Maniac (0: none), who may have been the attacker instead (HunterFrom).
        int maniacKinds = headerInts.Length > 20 ? headerInts[20] : 0;
        double approachWeight = 1.0;
        for (int c = 0; c < baseCardCount; c++)
        {
            int off = c * CardStride;
            int kind = cardInts[off];
            int flags = cardInts[off + 1];
            if (kind == KindReport && (flags & (FlagExcludesRole | FlagQuoted)) == FlagExcludesRole && !MadeUp(off) && !Lied(off))
            {
                if (!Broken(off))
                {
                    ruledOut = cardInts[off + 18];
                }
                continue;
            }
            if (kind == KindReport && (flags & (FlagStartTrio | FlagQuoted)) == FlagStartTrio && !MadeUp(off) && !Lied(off) && !Broken(off))
            {
                int trioEvil = cardInts[off + 20] & world.Evil;
                if (System.Numerics.BitOperations.PopCount((uint)trioEvil) == 1)
                {
                    notFirst |= trioEvil;
                    int since = cardInts[off + 11];
                    if (demon >= 0 && trioEvil == 1 << demon && (since & (1 << (15 + demon))) != 0)
                    {
                        roseAfter = since & 0x7FFF & world.Evil & ~trioEvil;
                        rose = roseAfter != 0;   // nobody it can follow: the reading is wrong here, which its own table says
                    }
                }
                continue;
            }
            if (kind == KindOwnFace && (flags & FlagQuoted) == 0 && !MadeUp(off) && !Lied(off))
            {
                metFace = cardInts[off + 5];
                continue;
            }
            if (kind != KindReport || (flags & FlagQuoted) != 0 || cardInts[off + 5] != RoleVeteran || MadeUp(off) || Lied(off))
            {
                continue;
            }
            if (demon < 0)
            {
                return 0.0;
            }
            int validDemonMask = cardInts[off + 11];
            if (maniacKinds > 0)
            {
                approachWeight *= HunterFrom(demon, world.Evil & ~(1 << demon), validDemonMask, cardInts[off + 20], cardInts[off + 21], maniacKinds);
                if (approachWeight <= 0.0)
                {
                    return 0.0;
                }
            }
            else if ((validDemonMask & (1 << demon)) == 0)
            {
                return 0.0;
            }
        }

        // A sound Gainsayer who says no Changeling was dealt and a good soul who met one can't both be right: whoever blames
        // a Changeling for a sighting of them is lying, or the Gainsayer is (Michael, Dec 27; playtest 76676).
        if (ruledOut >= 0 && metFace == ruledOut)
        {
            return 0.0;
        }

        // 5. Activity routing gate (lines 187-200)
        bool live = bluffs;
        if (routesAvailable && !routesOkay && !live)
        {
            return 0.0;
        }

        // 6. _fits(...) role assignment & Hall matching (lines 206-331)
        int all = (1 << peopleCount) - 1;
        int evil = world.Evil;
        int good = all & ~evil;
        int minions = demon >= 0 ? (evil & ~(1 << demon)) : evil;

        double markedRoleWeight = 1.0;

        int maxRolesCap = Math.Max(64, (publicRolesInts.Length / 2) + baseCardCount * 2 + 8);
        Span<int> assignRoles = maxRolesCap <= 128 ? stackalloc int[128] : new int[maxRolesCap];
        Span<int> assignMasks = maxRolesCap <= 128 ? stackalloc int[128] : new int[maxRolesCap];
        int assignCount = 0;

        if (ownPersonIdx >= 0 && ownRoleId >= 0)
        {
            AssignRole(assignRoles, assignMasks, ref assignCount, ownRoleId, 1 << ownPersonIdx);
        }

        // Where today's Demon took over, they hold the Scion's place, dealt it, and whoever they followed the Demon's: here, and in the
        // Archivist's and the Gravedigger's readings below, as a Registrar's register has it (Codex on #1571).
        if (rose && !TookOver(assignRoles, assignMasks, ref assignCount, demon, roseAfter & ~notFirst))
        {
            return 0.0;
        }

        for (int p = 0; p + 1 < publicRolesInts.Length; p += 2)
        {
            int pIdx = publicRolesInts[p];
            int rId = publicRolesInts[p + 1];
            if (pIdx < 0 || (evil & (1 << pIdx)) != 0 || !AssignRole(assignRoles, assignMasks, ref assignCount, rId, 1 << pIdx))
            {
                return 0.0;
            }
        }

        if (hasCurse && curseExecutedIdx >= 0)
        {
            if (!AssignRole(assignRoles, assignMasks, ref assignCount, RoleRevenant, (1 << curseExecutedIdx) & minions))
            {
                return 0.0;
            }
        }

        int maybeFollowed = 0;   // whom today's Demon may have risen after, where a Marked soul may explain the Archivist instead
        int seerSourceToken = -1;
        int seerSourceIdx = -1;
        Span<int> seerReadingsStack = stackalloc int[128];
        // The Demon of each Seer reading's night (a Scion may have risen since; slots 20-23).
        Span<int> seerDemonStack = stackalloc int[32];
        List<int>? seerDemonOverflow = null;
        // Who was hanged after each Seer reading (slot 11).
        Span<int> seerLater = baseCardCount <= 128 ? stackalloc int[128] : new int[baseCardCount];
        List<int>? seerReadingsOverflow = null;
        int seerReadingCount = 0;
        bool seerDemonShifted = false;
        int seerShiftedTo = 0;
        int veteranNight = -1;
        int martyrTargetToken = 0;
        bool martyrMarkedWeighed = false;
        int coronerTargetToken = 0;
        int coronerChosenDay = 0;
        // The good gifts a sound Coroner's list has, and those claimed by someone evil or good here (bits by role id).
        bool anyListed = headerInts.Length > 22 && headerInts[22] != 1000;
        long listed = 0, evilClaims = 0, goodClaims = 0;
        bool hasRegistrar = false;
        int regRisen = 0;   // the Demon, where it may be a Scion that rose since the register was read
        Span<int> regRoles = stackalloc int[3];
        int regMinionBits = 0;
        int regNoMask = 0;
        int regYesMask = 0;
        // The nights a Registrar checked this world's Marked soul and was told "yes": each is its
        // own registration (Codex on #797), while regYesTargets holds each target once.
        long regMarkedYesNights = 0;
        Span<int> regYesTargets = stackalloc int[32];
        int regYesCount = 0;

        Span<int> thR0Stack = stackalloc int[16];
        Span<int> thR1Stack = stackalloc int[16];
        Span<int> thPickStack = stackalloc int[16];
        int thCount = 0;

        bool worldHasConverted = world.HasConverted;
        int worldConverted = world.ConvertedRaw;

        // 6a. Base live cards
        for (int c = 0; c < baseCardCount; c++)
        {
            int off = c * CardStride;
            int flags = cardInts[off + 1];
            if ((flags & FlagQuoted) != 0)
            {
                continue;
            }
            int kind = cardInts[off];
            if (kind == KindTownHall)
            {
                int r0 = cardInts[off + 13];
                int r1 = cardInts[off + 14];
                int pickMode = cardInts[off + 15];
                if (r0 < 0 || r1 < 0 || r0 == r1 || pickMode == 3 || thCount >= 16)
                {
                    return 0.0;
                }
                thR0Stack[thCount] = r0;
                thR1Stack[thCount] = r1;
                thPickStack[thCount] = pickMode;
                thCount++;
                continue;
            }
            if (kind == KindTotem)
            {
                int candidates = cardInts[off + 13];
                if (!AssignRole(assignRoles, assignMasks, ref assignCount, RoleRevenant, candidates & minions))
                {
                    return 0.0;
                }
                continue;
            }
            if (kind == KindEventMartyr)
            {
                int actor = cardInts[off + 13];
                int saved = cardInts[off + 14];
                if (actor < 0 || saved < 0 || (evil & ((1 << actor) | (1 << saved))) != 0
                    || !AssignRole(assignRoles, assignMasks, ref assignCount, RoleMartyr, 1 << actor))
                {
                    return 0.0;
                }
                continue;
            }
            if (kind == KindSecretClaim)
            {
                // A claimed burden (docs/design/burdens.md). A good claimant knows their own
                // burden, so their claim holds; an evil claimant (by alignment when they spoke,
                // as for readings) may be bluffing, so the claim says nothing. Two claims to a
                // one-holder burden then can't both come from good people.
                int claimant = cardInts[off + 2];
                int burden = cardInts[off + 19];
                if (claimant < 0 || burden == 0 || (flags & FlagContentOnly) != 0)
                {
                    continue;
                }
                bool claimantEvil = (evil & (1 << claimant)) != 0;
                if (worldHasConverted && !viewIsEmpty)
                {
                    int claimTick = cardInts[off + 12];
                    claimantEvil = claimantEvil || (worldConverted == claimant && hasCurse && claimTick >= curseFrom && claimTick < curseUntil);
                }
                int burdenMod = burden - 1;
                bool holds = burdenMod == WorldEntry.ModMarked
                    ? world.Marked == claimant
                    : world.EffectiveModifier == burdenMod && (world.Holders & (1 << claimant)) != 0;
                if ((flags & FlagMissedTrigger) != 0)
                {
                    // A missed forced trigger: a real holder would have claimed it then, turned
                    // or not, so they don't hold it; and a good claimant can't claim a burden
                    // they don't hold. Only an evil non-holder is left.
                    if (holds || !claimantEvil)
                    {
                        return 0.0;
                    }
                    continue;
                }
                if (claimantEvil)
                {
                    continue;
                }
                // Impossible pairs (slot 13; RoleConstraints.forbidding_claim_tick): the deal
                // never puts this burden on a gift the claimant also claimed, so a good
                // claimant (good when they claimed the gift too) can't truly claim both.
                int forbidTick = cardInts[off + 13];
                if (forbidTick >= 0)
                {
                    bool roleClaimEvil = worldHasConverted && !viewIsEmpty && worldConverted == claimant && hasCurse
                        && forbidTick >= curseFrom && forbidTick < curseUntil;
                    if (!roleClaimEvil)
                    {
                        return 0.0;
                    }
                }
                if (!holds)
                {
                    return 0.0;
                }
                continue;
            }
            if (kind != KindReport && kind != KindClaim)
            {
                continue;
            }

            int source = cardInts[off + 2];
            if (source < 0)
            {
                return 0.0;
            }

            bool contentOnly = (flags & FlagContentOnly) != 0;

            // A relayed reading in a live world where its relayer is evil: invented, so it
            // says nothing about the dead source's role or reading.
            if (!contentOnly && live && (flags & FlagHasRelaySource) != 0)
            {
                int relayer = cardInts[off + 6];
                if (relayer >= 0 && (evil & (1 << relayer)) != 0)
                {
                    continue;
                }
            }

            if (!contentOnly && live && PassersEvil(cardInts[off + SlotPassers], evil, worldHasConverted ? worldConverted : -1))
            {
                continue;
            }

            bool sourceEvil = (evil & (1 << source)) != 0;
            if (worldHasConverted && !viewIsEmpty)
            {
                int stmtTick = cardInts[off + 12];
                sourceEvil = ((evil & (1 << source)) != 0)
                    || (worldConverted == source && hasCurse && stmtTick >= curseFrom && stmtTick < curseUntil);
            }

            if (sourceEvil && !contentOnly)
            {
                if (live && (flags & FlagInferred) == 0)
                {
                    int bluffed = cardInts[off + 5];
                    if (anyListed && bluffed >= 0 && bluffed < 60)
                    {
                        evilClaims |= 1L << bluffed;
                    }
                    continue;
                }
                return 0.0;
            }

            int roleId = cardInts[off + 5];
            if (anyListed && !contentOnly && roleId >= 0 && roleId < 60)
            {
                goodClaims |= 1L << roleId;
            }
            if (!contentOnly && !AssignRole(assignRoles, assignMasks, ref assignCount, roleId, 1 << source))
            {
                return 0.0;
            }

            if (kind == KindClaim)
            {
                // Impossible pairs for unclaimed holders (slot 13; role_constraints.gd
                // forbidden_burdens): a good claimant (good when they claimed it) holds the
                // gift, and the deal never puts these burdens on it (Michael, Nov 21).
                int forbidden = cardInts[off + 13];
                if (forbidden != 0 && !contentOnly)
                {
                    int held = world.Marked == source ? WorldEntry.ModMarked
                        : ((world.Holders & (1 << source)) != 0 ? world.EffectiveModifier : -1);
                    if (held >= 0 && (forbidden & (1 << held)) != 0)
                    {
                        return 0.0;
                    }
                }
                continue;
            }

            if (roleId == RoleGravedigger && (flags & FlagGravediggerExecOk) == 0)
            {
                return 0.0;
            }

            int pairMask = cardInts[off + 13];
            if (pairMask < 0)
            {
                return 0.0;
            }
            int selectedMask = cardInts[off + 14];
            if (selectedMask < 0)
            {
                return 0.0;
            }

            // The world's Delusional holder in play reads at random: like an evil teller's,
            // their reading's content says nothing here, and the false-report likelihood
            // (CaseEval: q for a source that can't read healthily) already prices it, so
            // checking it as well charged a Delusional teller's wrong reading twice (Codex,
            // #183). They still hold the gift (the claim above), and the gift's own acts stay
            // checked: a Martyr's or Coroner's one chosen target, a Veteran's one night. The
            // listener's own readings too (shared Delusion doubt, Michael, Nov 22): in its worlds
            // as the Delusional holder they say anything, priced by CaseEval at the gift's draw,
            // and those worlds start at Tuning.Workshop.OWN_DELUSION_PRIOR (CaseEval._own_counts),
            // so agreement lowers the doubt and a clash raises it, instead of a clash ruling the
            // world out (#194's check, which kept "I may be the Delusional one" from mattering).
            bool deludedReader = live && !contentOnly
                && world.EffectiveModifier == WorldEntry.ModDelusional && (world.Holders & (1 << source)) != 0;
            // A reading under a fallen omen (burdens prototype): every good person was poisoned
            // that night, the listener too, so its content says nothing in worlds where the
            // hanged claimant truly held Ill-Omened.
            bool omenReader = live && !contentOnly && (flags & FlagOmenWindow) != 0
                && world.EffectiveModifier == WorldEntry.ModIllOmened && (world.Holders & headerInts[14]) != 0;
            // A Registrar's night-0 slate is always valid, healthy or not (#729): only its
            // night-1+ yes/no checks can be wrong, so a broken Registrar's card keeps its slate
            // and skips the check (Michael, Dec 4).
            bool registrarSlateOnly = (deludedReader || omenReader) && roleId == RoleRegistrar;
            if ((deludedReader || omenReader) && roleId != RoleMartyr && roleId != RoleCoroner && roleId != RoleVeteran && roleId != RoleRegistrar)
            {
                continue;
            }

            // A gift missing from a sound Coroner's list never worked on that person: a good reader who names them had a
            // broken one, which this town rules out (their doubt covers a poisoned night: CaseEval._doubted_role_fits).
            for (int l = 0; l < listCount && !contentOnly && !deludedReader && !omenReader; l++)
            {
                if ((cardInts[off + SlotChose] & lists[l * 3]) != 0
                    && roleId < 60 && (lists[l * 3 + 1 + roleId / 30] & (1 << (roleId % 30))) == 0)
                {
                    return 0.0;
                }
            }

            // The same face twice on a Night Watch list: some Minion alive that night holds the
            // Changeling, or the list can't hold as told (FlagSameFace). Checked after the
            // Delusional and fallen-omen exemptions: a broken watcher's list says anything, so a
            // repeat there needs no Changeling (shared Delusion doubt, Michael, Nov 22; Codex, #957).
            if (roleId == RoleNightwatch && (flags & FlagSameFace) != 0
                && !AssignRole(assignRoles, assignMasks, ref assignCount, cardInts[off + 15], cardInts[off + 11] & minions))
            {
                return 0.0;
            }

            if ((flags & FlagRoleInGroup) != 0)
            {
                int groupMode = cardInts[off + 15];
                int groupMask;
                if (groupMode == 0) // "pair"
                {
                    groupMask = pairMask;
                    if (selectedMask != 0)
                    {
                        groupMask &= selectedMask;
                    }
                }
                else
                {
                    int target = cardInts[off + 16];
                    if (target < 0)
                    {
                        return 0.0;
                    }
                    groupMask = 1 << target;
                }

                int readRoleId = cardInts[off + 18];
                bool evilRole = (flags & FlagReadRoleEvil) != 0;
                // A Marked target registering evil lets an honest reader get this result, but it doesn't make
                // it true: the content-only mask (graded challenges) skips the exception (Codex, #142).
                if (groupMode != 0 && !contentOnly && (flags & FlagMarkedRegisters) != 0 && evilRole && world.Marked >= 0 && (groupMask & (1 << world.Marked)) != 0)
                {
                    // A Marked soul "may register as evil" (the rules text): the judge reads a
                    // Gravedigger's check of one soul at Tuning.Setup.MARKED_CHECK_CHANCE, "more often
                    // than not, but by no means a guarantee" (Michael, Dec 6). Not the sim's own
                    // rate (GRAVEDIGGER.marked_evil_chance), which no player can know.
                    markedRoleWeight *= MarkedCheckChance;
                    continue;
                }

                int poolKind = cardInts[off + 17];
                int poolMask = good;
                switch (poolKind)
                {
                    case PoolMinion:
                        poolMask = minions;
                        break;
                    case PoolDemon:
                        poolMask = demon >= 0 ? (1 << demon) : 0;
                        break;
                    case PoolAny:
                        poolMask = (readRoleId == RoleDemon && demon >= 0) ? (1 << demon) : (evilRole ? minions : good);
                        break;
                }

                bool markedInPair = groupMode == 0 && !contentOnly && (flags & FlagMarkedRegisters) != 0 && evilRole && world.Marked >= 0 && world.Marked != source && (groupMask & (1 << world.Marked)) != 0;
                int among = groupMask & poolMask;
                if (readRoleId == RoleScion && groupMode == 0 && demon >= 0 && (groupMask & (1 << demon)) != 0
                    && (cardInts[off + 11] & (1 << (15 + demon))) != 0)
                {
                    // The Scion of this pair may be the Demon now, where someone evil has been hanged since, while it lived (slot 11,
                    // RoleConstraints.risen_since): an honest Archivist who found it isn't wrong for its having risen (playtest 84166's
                    // Kiran). The one hanged was the Demon it took over from, so not someone a sound Chronicler needs to have been a
                    // Minion: both readings are of one past (84166's Edda; Bailiff, Dec 27).
                    int followed = cardInts[off + 11] & 0x7FFF & minions & ~notFirst;
                    if (followed != 0 && among == 0 && markedInPair)
                    {
                        // The Marked soul may be why, with nobody risen: settled once every other reading is in (Codex on #1571).
                        maybeFollowed = followed;
                        continue;
                    }
                    if (followed != 0)
                    {
                        if (among == 0)
                        {
                            rose = true;
                            if (!TookOver(assignRoles, assignMasks, ref assignCount, demon, followed))
                            {
                                return 0.0;
                            }
                        }
                        among |= 1 << demon;
                    }
                }

                if (readRoleId == RoleDemon && groupMode != 0)
                {
                    int gdTarget = cardInts[off + 16];
                    if (demon == gdTarget)
                    {
                        if (!AssignRole(assignRoles, assignMasks, ref assignCount, RoleDemon, 1 << gdTarget))
                        {
                            return 0.0;
                        }
                    }
                    else
                    {
                        int scionAliveMask = cardInts[off + 11];
                        if (scionAliveMask != 0 && demon >= 0 && (scionAliveMask & (1 << demon)) != 0 && (minions & ~notFirst & (1 << gdTarget)) != 0)
                        {
                            rose = true;
                            if (!TookOver(assignRoles, assignMasks, ref assignCount, demon, 1 << gdTarget))
                            {
                                return 0.0;
                            }
                        }
                        else
                        {
                            return 0.0;
                        }
                    }
                }
                else
                {
                    int savedCount = assignCount;
                    int savedIdx = -1;
                    int savedMask = 0;
                    if (markedInPair)
                    {
                        for (int ai = 0; ai < assignCount; ai++)
                        {
                            if (assignRoles[ai] == readRoleId)
                            {
                                savedIdx = ai;
                                savedMask = assignMasks[ai];
                                break;
                            }
                        }
                    }
                    if ((ruledOut >= 0 && readRoleId == ruledOut) || !AssignRole(assignRoles, assignMasks, ref assignCount, readRoleId, among))
                    {
                        if (markedInPair)
                        {
                            assignCount = savedCount;
                            if (savedIdx >= 0)
                            {
                                assignMasks[savedIdx] = savedMask;
                            }
                            markedRoleWeight *= ArchivistMarkedWeight(minions, readRoleId, assignRoles, assignMasks, assignCount, scriptMinionCount, markedEvil, archMarkedRealRole);
                            continue;
                        }
                        return 0.0;
                    }
                }
            }
            else if (roleId == RoleCoroner)
            {
                int eTarget = cardInts[off + 16];
                int eToken = cardInts[off + 17];
                if (eToken == 0 || eTarget < 0 || eTarget == source)
                {
                    return 0.0;
                }
                if (coronerTargetToken != 0 && coronerTargetToken != eToken)
                {
                    return 0.0;
                }
                coronerTargetToken = eToken;
                int chosenDay = cardInts[off + 18];
                if (coronerChosenDay > 0 && chosenDay > 0 && chosenDay != coronerChosenDay)
                {
                    return 0.0;
                }
                coronerChosenDay = Math.Max(coronerChosenDay, chosenDay);
                if ((flags & FlagCoronerAssigned) != 0)
                {
                    continue;
                }
                if ((flags & FlagCoronerRead) == 0 || (flags & FlagCoronerDeadOk) == 0)
                {
                    return 0.0;
                }
                if (deludedReader || omenReader)
                {
                    continue;
                }
                if ((flags & FlagMarkedRegisters) != 0)
                {
                    // Their side when they died: one the Revenant had turned was evil then.
                    int deathTick = cardInts[off + 19];
                    bool wasEvil = (evil & (1 << eTarget)) != 0
                        || (worldHasConverted && worldConverted == eTarget && hasCurse && deathTick >= curseFrom && deathTick < curseUntil);
                    if ((flags & FlagReadRoleEvil) == 0)
                    {
                        if (wasEvil)
                        {
                            return 0.0;
                        }
                    }
                    else if (!wasEvil)
                    {
                        if (contentOnly || world.Marked != eTarget)
                        {
                            return 0.0;
                        }
                        markedRoleWeight *= MarkedCheckChance; // as the Gravedigger (Michael, Dec 6)
                    }
                }
                listed |= (uint)(cardInts[off + 20] & ~cardInts[off + 22]) | ((long)(cardInts[off + 21] & ~cardInts[off + 23]) << 30);
                // Every role on the list worked on them, so it's in play: a Minion's among the Minions, any other among the good.
                for (int slot = 0; slot < 2; slot++)
                {
                    int minionBits = cardInts[off + 22 + slot];
                    for (int bits = cardInts[off + 20 + slot]; bits != 0; bits &= bits - 1)
                    {
                        int bit = System.Numerics.BitOperations.TrailingZeroCount(bits);
                        int pool = (minionBits & (1 << bit)) != 0 ? minions : good;
                        if (!AssignRole(assignRoles, assignMasks, ref assignCount, slot * 30 + bit, pool))
                        {
                            return 0.0;
                        }
                    }
                }
            }
            else if (roleId == RoleRegistrar)
            {
                int regMeta = cardInts[off + 23];
                if (regMeta < 0)
                {
                    return 0.0;
                }
                int r0 = cardInts[off + 20];
                int r1 = cardInts[off + 21];
                int r2 = cardInts[off + 22];
                // Someone evil hanged since may have been the Demon it wasn't told of, and today's Demon the Scion on its register.
                if (demon >= 0 && (cardInts[off + 11] & evil & ~(1 << demon)) != 0)
                {
                    regRisen = 1 << demon;
                }
                if (!hasRegistrar)
                {
                    hasRegistrar = true;
                    regRoles[0] = r0;
                    regRoles[1] = r1;
                    regRoles[2] = r2;
                    regMinionBits = regMeta & 7;
                }
                else
                {
                    bool r0In = (r0 == regRoles[0] || r0 == regRoles[1] || r0 == regRoles[2]);
                    bool r1In = (r1 == regRoles[0] || r1 == regRoles[1] || r1 == regRoles[2]);
                    bool r2In = (r2 == regRoles[0] || r2 == regRoles[1] || r2 == regRoles[2]);
                    if (!r0In || !r1In || !r2In)
                    {
                        return 0.0;
                    }
                }
                if ((regMeta & (1 << 3)) != 0 && !registrarSlateOnly)
                {
                    int rTarget = cardInts[off + 16];
                    if (rTarget < 0 || rTarget == source)
                    {
                        return 0.0;
                    }
                    if ((regMeta & (1 << 4)) != 0)
                    {
                        int rNight = cardInts[off + 9];
                        if (rTarget == world.Marked && rNight >= 0 && rNight < 64)
                        {
                            regMarkedYesNights |= 1L << rNight;
                        }
                        if ((regYesMask & (1 << rTarget)) == 0)
                        {
                            if (regYesCount >= regYesTargets.Length)
                            {
                                return 0.0;
                            }
                            regYesMask |= (1 << rTarget);
                            regYesTargets[regYesCount++] = rTarget;
                        }
                    }
                    else
                    {
                        regNoMask |= (1 << rTarget);
                    }
                }
            }
            else if (roleId == RoleVeteran)
            {
                int cardNight = cardInts[off + 9];
                if (veteranNight >= 0 && veteranNight != cardNight)
                {
                    return 0.0;
                }
                veteranNight = cardNight;
            }
            else if (roleId == RoleMartyr)
            {
                int mToken = cardInts[off + 17];
                if (martyrTargetToken != 0 && martyrTargetToken != mToken)
                {
                    return 0.0;
                }
                martyrTargetToken = mToken;
                if ((flags & FlagMartyrEvil) != 0)
                {
                    if ((flags & FlagMartyrExecutedOk) == 0)
                    {
                        return 0.0;
                    }
                    if (!deludedReader && !omenReader)
                    {
                        int target = cardInts[off + 16];
                        // A condemned the Revenant turned evil registers evil at a hanging inside
                        // the curse (slot 20: the hanging's tick, or -1; Codex, #183).
                        int hangTick = cardInts[off + 20];
                        bool turnedAtHang = target >= 0 && hangTick >= 0 && hasCurse && worldConverted == target
                            && hangTick >= curseFrom && hangTick < curseUntil;
                        if (target < 0 || ((evil & (1 << target)) == 0 && !turnedAtHang && (contentOnly || world.Marked != target)))
                        {
                            return 0.0;
                        }
                        // A good Marked target "registers as evil" to the Martyr at the judge's
                        // Marked check chance, as every reader (Michael, Dec 6); one declaration
                        // weighs once however many cards carry it.
                        if ((evil & (1 << target)) == 0 && !turnedAtHang && !martyrMarkedWeighed)
                        {
                            markedRoleWeight *= MarkedCheckChance;
                            martyrMarkedWeighed = true;
                        }
                    }
                }
            }
            else if (roleId == RoleSeer)
            {
                int srcTok = cardInts[off + 3];
                if (seerSourceToken >= 0 && seerSourceToken != srcTok)
                {
                    return 0.0;
                }
                seerSourceToken = srcTok;
                seerSourceIdx = source;
                int ping = selectedMask != 0 ? selectedMask : pairMask;
                int yesInt = (flags & FlagSeerYes) != 0 ? 1 : 0;
                int reasonCode = cardInts[off + 19];
                seerLater[seerReadingCount] = cardInts[off + 11];
                int demonThen = demon;
                for (int k = 0; k < 2; k++)
                {
                    int hx = cardInts[off + 20 + 2 * k];
                    int hAlive = cardInts[off + 21 + 2 * k];
                    if (hx >= 0 && hx != demonThen && demonThen >= 0 && (evil & (1 << hx)) != 0 && (hAlive & (1 << demonThen)) != 0)
                    {
                        demonThen = hx;
                    }
                }
                if (demonThen != demon)
                {
                    seerDemonShifted = true;
                    seerShiftedTo |= 1 << demonThen;
                }
                if (seerDemonOverflow == null && seerReadingCount < seerDemonStack.Length)
                {
                    seerDemonStack[seerReadingCount] = demonThen;
                }
                else
                {
                    if (seerDemonOverflow == null)
                    {
                        seerDemonOverflow = new List<int>(seerReadingCount + 4);
                        for (int k = 0; k < seerReadingCount; k++)
                        {
                            seerDemonOverflow.Add(seerDemonStack[k]);
                        }
                    }
                    seerDemonOverflow.Add(demonThen);
                }

                if (seerReadingsOverflow == null && (seerReadingCount + 1) * 4 <= seerReadingsStack.Length)
                {
                    int b = seerReadingCount * 4;
                    seerReadingsStack[b] = yesInt;
                    seerReadingsStack[b + 1] = pairMask;
                    seerReadingsStack[b + 2] = ping;
                    seerReadingsStack[b + 3] = reasonCode;
                }
                else
                {
                    if (seerReadingsOverflow == null)
                    {
                        seerReadingsOverflow = new List<int>((seerReadingCount + 4) * 4);
                        for (int k = 0; k < seerReadingCount * 4; k++)
                        {
                            seerReadingsOverflow.Add(seerReadingsStack[k]);
                        }
                    }
                    seerReadingsOverflow.Add(yesInt);
                    seerReadingsOverflow.Add(pairMask);
                    seerReadingsOverflow.Add(ping);
                    seerReadingsOverflow.Add(reasonCode);
                }
                seerReadingCount++;
            }
        }

        // 6b. Inferred Medium claims from _routing_cards (inferred = true, statement_tick = 1)
        for (int r = 0; r < relayMediumSourceIndices.Length; r++)
        {
            int source = relayMediumSourceIndices[r];
            // Every account in their name made up by whoever passed it on: they never spoke (Codex on #1376).
            bool spoke = false;
            for (int c = 0; c < baseCardCount && !spoke; c++)
            {
                int off = c * CardStride;
                spoke = (cardInts[off + 1] & (FlagHasRelaySource | FlagQuoted)) == FlagHasRelaySource
                    && cardInts[off + 6] == source && !MadeUp(off);
            }
            if (!spoke)
            {
                continue;
            }
            if (source < 0)
            {
                return 0.0;
            }
            bool sourceEvil = (evil & (1 << source)) != 0;
            if (worldHasConverted && !viewIsEmpty)
            {
                sourceEvil = sourceEvil || (worldConverted == source && hasCurse && 1 >= curseFrom && 1 < curseUntil);
            }
            if (sourceEvil)
            {
                // In play an evil relayer is bluffing Medium, like any claim (6a).
                if (live)
                {
                    continue;
                }
                return 0.0;
            }
            if (!AssignRole(assignRoles, assignMasks, ref assignCount, RoleMedium, 1 << source))
            {
                return 0.0;
            }
        }

        // 6c. Inferred Lamplighter claims from routes.forced_lamp (when routesAvailable && routesOkay)
        if (routesAvailable && routesOkay)
        {
            for (int f = 0; f < forcedLampIndices.Length; f++)
            {
                int lampIdx = forcedLampIndices[f];
                if (demon == lampIdx)
                {
                    continue;
                }
                if (lampIdx < 0)
                {
                    return 0.0;
                }
                bool sourceEvil = (evil & (1 << lampIdx)) != 0;
                if (worldHasConverted && !viewIsEmpty)
                {
                    sourceEvil = sourceEvil || (worldConverted == lampIdx && hasCurse && 1 >= curseFrom && 1 < curseUntil);
                }
                if (sourceEvil)
                {
                    return 0.0;
                }
                if (!AssignRole(assignRoles, assignMasks, ref assignCount, RoleLamplighter, 1 << lampIdx))
                {
                    return 0.0;
                }
            }
        }

        if (maybeFollowed != 0)
        {
            int before = assignCount;
            Span<int> was = stackalloc int[128];
            Span<int> kept = assignCount <= 128 ? was.Slice(0, assignCount) : new int[assignCount];
            assignMasks.Slice(0, before).CopyTo(kept);
            if (ruledOut != RoleScion && TookOver(assignRoles, assignMasks, ref assignCount, demon, maybeFollowed)
                && Matching(assignMasks.Slice(0, assignCount), assignCount - 1, 0))
            {
                rose = true;
            }
            else
            {
                assignCount = before;
                kept.CopyTo(assignMasks);
                markedRoleWeight *= ArchivistMarkedWeight(minions, RoleScion, assignRoles, assignMasks, assignCount, scriptMinionCount, markedEvil, archMarkedRealRole);
            }
        }

        for (int a = 0; ruledOut >= 0 && a < assignCount; a++)
        {
            if (assignRoles[a] == ruledOut)
            {
                return 0.0;
            }
        }

        double seerWeight = 1.0;
        if (seerSourceToken >= 0)
        {
            ReadOnlySpan<int> readingsSpan = seerReadingsOverflow != null
                ? System.Runtime.InteropServices.CollectionsMarshal.AsSpan(seerReadingsOverflow)
                : seerReadingsStack.Slice(0, seerReadingCount * 4);
            ReadOnlySpan<int> demonsSpan = seerDemonOverflow != null
                ? System.Runtime.InteropServices.CollectionsMarshal.AsSpan(seerDemonOverflow)
                : seerDemonStack.Slice(0, seerReadingCount);
            int rhPool = good & ~(1 << seerSourceIdx);
            // A: every reading read the Demon now (a hanged evil soul was a Minion).
            seerWeight = SeerRhWeight(rhPool, demon, world.Marked, readingsSpan, ReadOnlySpan<int>.Empty);
            if (rose)
            {
                // The other readings settle that today's Demon took over, and after whom: each reading was of that one until they were
                // hanged, and of today's Demon since, whoever else was hanged later (Codex on #1571).
                seerWeight = 0.0;
                int firsts = 0;
                for (int a = 0; a < assignCount; a++)
                {
                    firsts |= assignRoles[a] == RoleDemon ? assignMasks[a] : 0;
                }
                Span<int> then = seerReadingCount <= 128 ? stackalloc int[128] : new int[seerReadingCount];
                for (; firsts != 0; firsts &= firsts - 1)
                {
                    int first = System.Numerics.BitOperations.TrailingZeroCount(firsts);
                    for (int i = 0; i < seerReadingCount; i++)
                    {
                        then[i] = (seerLater[i] & (1 << first)) != 0 ? first : demon;
                    }
                    seerWeight = Math.Max(seerWeight, SeerRhWeight(rhPool, demon, world.Marked, readingsSpan, then.Slice(0, seerReadingCount)));
                }
            }
            bool bPossible = !rose && seerDemonShifted && (seerShiftedTo & notFirst) == 0
                && !RoleHeldByOther(assignRoles.Slice(0, assignCount), assignMasks.Slice(0, assignCount), RoleScion, demon);
            for (int hb = seerShiftedTo; bPossible && hb != 0; hb &= hb - 1)
            {
                // A hanged soul whose role is pinned (a public Revenant, say) wasn't the Demon.
                int hIdx = System.Numerics.BitOperations.TrailingZeroCount(hb);
                bPossible = !RoleHeldByOther(assignRoles.Slice(0, assignCount), assignMasks.Slice(0, assignCount), RoleDemon, hIdx);
            }
            if (bPossible)
            {
                // B: the hanged soul was the Demon then and the Demon now is its risen Scion. Its
                // prior odds against A on this evil team: the original Demon is any of the team
                // alike, and B also needs the Demon now dealt the Scion, one Minion role of the
                // script's (unknown script: one of the team's Minion places).
                int minionRoles = scriptMinionCount > 0 ? scriptMinionCount : Math.Max(1, System.Numerics.BitOperations.PopCount((uint)evil) - 1);
                double r = 1.0 / minionRoles;
                double wB = SeerRhWeight(rhPool, demon, world.Marked, readingsSpan, demonsSpan);
                seerWeight = (seerWeight + r * wB) / (1.0 + r);
            }
            if (seerWeight <= 0.0)
            {
                return 0.0;
            }
        }

        double finalWeight = seerWeight * markedRoleWeight * approachWeight;
        // A gift really in play, claimed only by evil: its holder has said nothing, and evil seldom dares (Michael, Dec 25;
        // Tuning.Workshop.LISTED_GIFT_BLUFF_ODDS). Weighed against how likely a claimant is to be good before anything's known, so a
        // list that bears a claim out speaks for its Coroner too, not against them.
        for (long left = listed & (evilClaims | goodClaims); left != 0; left &= left - 1)
        {
            double dares = headerInts[22] / 1000.0;
            double goodShare = (System.Numerics.BitOperations.PopCount((uint)good) - 1.0) / Math.Max(1, peopleCount - 1);
            finalWeight *= ((goodClaims & left & -left) != 0 ? 1.0 : dares) / (goodShare + (1.0 - goodShare) * dares);
        }
        bool checkNonCurseRev = nonCurseExecMask != 0 && nonCurseRevWeight < 1.0;
        int revAssignIdx = -1;
        if (checkNonCurseRev)
        {
            for (int a = 0; a < assignCount; a++)
            {
                if (assignRoles[a] == RoleRevenant)
                {
                    revAssignIdx = a;
                    break;
                }
            }
        }

        if (hasRegistrar)
        {
            bool regHasRev = checkNonCurseRev && (revAssignIdx >= 0 || regRoles[0] == RoleRevenant || regRoles[1] == RoleRevenant || regRoles[2] == RoleRevenant);
            if (regHasRev)
            {
                double cleanOk = RegistrarWeight(
                    assignRoles,
                    assignMasks,
                    assignCount,
                    regRoles,
                    regMinionBits,
                    regNoMask,
                    regYesTargets.Slice(0, regYesCount),
                    world.Marked,
                    evil,
                    good,
                    minions,
                    thR0Stack.Slice(0, thCount),
                    thR1Stack.Slice(0, thCount),
                    thPickStack.Slice(0, thCount),
                    regMarkedYesNights,
                    nonCurseExecMask, risen: regRisen);
                if (cleanOk >= 1.0)
                {
                    return finalWeight;
                }
                double fallbackOk = RegistrarWeight(
                    assignRoles,
                    assignMasks,
                    assignCount,
                    regRoles,
                    regMinionBits,
                    regNoMask,
                    regYesTargets.Slice(0, regYesCount),
                    world.Marked,
                    evil,
                    good,
                    minions,
                    thR0Stack.Slice(0, thCount),
                    thR1Stack.Slice(0, thCount),
                    thPickStack.Slice(0, thCount),
                    regMarkedYesNights,
                    0, risen: regRisen);
                return finalWeight * Math.Max(cleanOk, fallbackOk * nonCurseRevWeight);
            }
            double regOk = RegistrarWeight(
                assignRoles,
                assignMasks,
                assignCount,
                regRoles,
                regMinionBits,
                regNoMask,
                regYesTargets.Slice(0, regYesCount),
                world.Marked,
                evil,
                good,
                minions,
                thR0Stack.Slice(0, thCount),
                thR1Stack.Slice(0, thCount),
                thPickStack.Slice(0, thCount),
                regMarkedYesNights,
                0, risen: regRisen);
            return finalWeight * regOk;
        }

        if (checkNonCurseRev && revAssignIdx >= 0 && (assignMasks[revAssignIdx] & nonCurseExecMask) != 0)
        {
            int fullRevMask = assignMasks[revAssignIdx];
            int cleanRevMask = fullRevMask & ~nonCurseExecMask;
            if (cleanRevMask != 0)
            {
                assignMasks[revAssignIdx] = cleanRevMask;
                bool cleanOk;
                if (thCount == 0)
                {
                    cleanOk = Matching(assignMasks.Slice(0, assignCount), assignCount - 1, 0);
                }
                else
                {
                    Span<int> forbiddenClean = stackalloc int[16];
                    cleanOk = TownHallMatches(
                        assignRoles,
                        assignMasks,
                        assignCount,
                        thR0Stack.Slice(0, thCount),
                        thR1Stack.Slice(0, thCount),
                        thPickStack.Slice(0, thCount),
                        0,
                        good,
                        forbiddenClean,
                        0);
                }
                assignMasks[revAssignIdx] = fullRevMask;
                if (cleanOk)
                {
                    return finalWeight;
                }
            }
            bool fallbackOk;
            if (thCount == 0)
            {
                fallbackOk = Matching(assignMasks.Slice(0, assignCount), assignCount - 1, 0);
            }
            else
            {
                Span<int> forbiddenFallback = stackalloc int[16];
                fallbackOk = TownHallMatches(
                    assignRoles,
                    assignMasks,
                    assignCount,
                    thR0Stack.Slice(0, thCount),
                    thR1Stack.Slice(0, thCount),
                    thPickStack.Slice(0, thCount),
                    0,
                    good,
                    forbiddenFallback,
                    0);
            }
            return fallbackOk ? finalWeight * nonCurseRevWeight : 0.0;
        }

        if (thCount == 0)
        {
            return Matching(assignMasks.Slice(0, assignCount), assignCount - 1, 0) ? finalWeight : 0.0;
        }
        Span<int> forbiddenRoles = stackalloc int[16];
        bool thOk = TownHallMatches(
            assignRoles,
            assignMasks,
            assignCount,
            thR0Stack.Slice(0, thCount),
            thR1Stack.Slice(0, thCount),
            thPickStack.Slice(0, thCount),
            0,
            good,
            forbiddenRoles,
            0);
        return thOk ? finalWeight : 0.0;
    }

    /// <summary>
    /// RegistrarMatches as a weight. A "yes" on a good Marked soul with a Minion on the slate may
    /// be the Marked registering, at the judge's Marked check chance per such yes (Michael,
    /// Dec 6), and is only needed where no real holder fits: 1 when the slate's roles fit as
    /// told, else MarkedCheckChance^k (k: the nights the Marked soul was told "yes") when they fit through it.
    /// </summary>
    private static double RegistrarWeight(
        ReadOnlySpan<int> curRoles,
        ReadOnlySpan<int> curMasks,
        int curCount,
        ReadOnlySpan<int> regRoles,
        int regMinionBits,
        int regNoMask,
        ReadOnlySpan<int> regYesTargets,
        int marked,
        int evil,
        int good,
        int minions,
        ReadOnlySpan<int> thR0,
        ReadOnlySpan<int> thR1,
        ReadOnlySpan<int> thPick,
        long markedYesNights,
        int revExcludeMask = 0, int risen = 0)
    {
        int markedYes = 0;
        if (marked >= 0 && regMinionBits != 0 && (evil & (1 << marked)) == 0 && regYesTargets.IndexOf(marked) >= 0)
        {
            markedYes = Math.Max(1, System.Numerics.BitOperations.PopCount((ulong)markedYesNights));
        }
        if (markedYes == 0)
        {
            return RegistrarMatches(curRoles, curMasks, curCount, regRoles, regMinionBits, regNoMask, regYesTargets,
                marked, evil, good, minions, thR0, thR1, thPick, revExcludeMask, risen) ? 1.0 : 0.0;
        }
        if (RegistrarMatches(curRoles, curMasks, curCount, regRoles, regMinionBits, regNoMask, regYesTargets,
            -1, evil, good, minions, thR0, thR1, thPick, revExcludeMask, risen))
        {
            return 1.0;
        }
        if (!RegistrarMatches(curRoles, curMasks, curCount, regRoles, regMinionBits, regNoMask, regYesTargets,
            marked, evil, good, minions, thR0, thR1, thPick, revExcludeMask, risen))
        {
            return 0.0;
        }
        double w = 1.0;
        for (int i = 0; i < markedYes; i++)
        {
            w *= MarkedCheckChance;
        }
        return w;
    }

    private static bool RegistrarMatches(
        ReadOnlySpan<int> curRoles,
        ReadOnlySpan<int> curMasks,
        int curCount,
        ReadOnlySpan<int> regRoles,
        int regMinionBits,
        int regNoMask,
        ReadOnlySpan<int> regYesTargets,
        int marked,
        int evil,
        int good,
        int minions,
        ReadOnlySpan<int> thR0,
        ReadOnlySpan<int> thR1,
        ReadOnlySpan<int> thPick,
        int revExcludeMask = 0, int risen = 0)
    {
        Span<int> baseRoles = stackalloc int[Math.Max(1, curCount)];
        Span<int> baseMasks = stackalloc int[Math.Max(1, curCount)];
        curRoles.Slice(0, curCount).CopyTo(baseRoles);
        curMasks.Slice(0, curCount).CopyTo(baseMasks);

        if (revExcludeMask != 0)
        {
            for (int a = 0; a < curCount; a++)
            {
                if (baseRoles[a] == RoleRevenant)
                {
                    baseMasks[a] &= ~revExcludeMask;
                    if (baseMasks[a] == 0)
                    {
                        return false;
                    }
                }
            }
        }

        Span<int> basePools = stackalloc int[3];
        for (int k = 0; k < 3; k++)
        {
            int rk = regRoles[k];
            basePools[k] = (((regMinionBits & (1 << k)) != 0) ? minions | (rk == RoleScion ? risen : 0) : good) & ~regNoMask;
            if (revExcludeMask != 0 && rk == RoleRevenant)
            {
                basePools[k] &= ~revExcludeMask;
            }
            for (int a = 0; a < curCount; a++)
            {
                if (baseRoles[a] == rk)
                {
                    baseMasks[a] &= ~regNoMask;
                    if (baseMasks[a] == 0)
                    {
                        return false;
                    }
                }
            }
        }

        return RegistrarYesStep(
            baseRoles.Slice(0, curCount),
            baseMasks.Slice(0, curCount),
            curCount,
            0,
            regRoles,
            regMinionBits,
            basePools,
            regYesTargets,
            marked,
            evil,
            good,
            thR0,
            thR1,
            thPick);
    }

    private static bool RegistrarYesStep(
        ReadOnlySpan<int> curRoles,
        ReadOnlySpan<int> curMasks,
        int curCount,
        int yIdx,
        ReadOnlySpan<int> regRoles,
        int regMinionBits,
        ReadOnlySpan<int> basePools,
        ReadOnlySpan<int> regYesTargets,
        int marked,
        int evil,
        int good,
        ReadOnlySpan<int> thR0,
        ReadOnlySpan<int> thR1,
        ReadOnlySpan<int> thPick)
    {
        if (yIdx >= regYesTargets.Length)
        {
            bool anyIn = false;
            for (int a = 0; a < curCount; a++)
            {
                int cr = curRoles[a];
                if (cr == regRoles[0] || cr == regRoles[1] || cr == regRoles[2])
                {
                    anyIn = true;
                    break;
                }
            }
            Span<int> fbBuf = stackalloc int[16];
            if (anyIn)
            {
                if (thR0.Length == 0)
                {
                    return Matching(curMasks.Slice(0, curCount), curCount - 1, 0);
                }
                return TownHallMatches(curRoles, curMasks, curCount, thR0, thR1, thPick, 0, good, fbBuf, 0);
            }

            Span<int> nextInRoles = stackalloc int[curCount + 1];
            Span<int> nextInMasks = stackalloc int[curCount + 1];
            for (int k = 0; k < 3; k++)
            {
                int bp = basePools[k];
                if (bp == 0)
                {
                    continue;
                }
                curRoles.Slice(0, curCount).CopyTo(nextInRoles);
                curMasks.Slice(0, curCount).CopyTo(nextInMasks);
                int nextInCount = curCount;
                if (!AssignRole(nextInRoles, nextInMasks, ref nextInCount, regRoles[k], bp))
                {
                    continue;
                }
                if (thR0.Length == 0)
                {
                    if (Matching(nextInMasks.Slice(0, nextInCount), nextInCount - 1, 0))
                    {
                        return true;
                    }
                }
                else
                {
                    fbBuf.Clear();
                    if (TownHallMatches(nextInRoles, nextInMasks, nextInCount, thR0, thR1, thPick, 0, good, fbBuf, 0))
                    {
                        return true;
                    }
                }
            }
            return false;
        }

        int t = regYesTargets[yIdx];
        int tBit = 1 << t;
        Span<int> nextRoles = stackalloc int[curCount + 1];
        Span<int> nextMasks = stackalloc int[curCount + 1];

        for (int k = 0; k < 3; k++)
        {
            if ((basePools[k] & tBit) == 0)
            {
                continue;
            }
            curRoles.Slice(0, curCount).CopyTo(nextRoles);
            curMasks.Slice(0, curCount).CopyTo(nextMasks);
            int nextCount = curCount;
            if (!AssignRole(nextRoles, nextMasks, ref nextCount, regRoles[k], tBit))
            {
                continue;
            }
            if (RegistrarYesStep(
                nextRoles.Slice(0, nextCount),
                nextMasks.Slice(0, nextCount),
                nextCount,
                yIdx + 1,
                regRoles,
                regMinionBits,
                basePools,
                regYesTargets,
                marked,
                evil,
                good,
                thR0,
                thR1,
                thPick))
            {
                return true;
            }
        }

        if (regMinionBits != 0 && marked == t && (evil & tBit) == 0)
        {
            if (RegistrarYesStep(
                curRoles,
                curMasks,
                curCount,
                yIdx + 1,
                regRoles,
                regMinionBits,
                basePools,
                regYesTargets,
                marked,
                evil,
                good,
                thR0,
                thR1,
                thPick))
            {
                return true;
            }
        }
        return false;
    }

    private static bool TownHallMatches(
        ReadOnlySpan<int> curRoles,
        ReadOnlySpan<int> curMasks,
        int curCount,
        ReadOnlySpan<int> thR0,
        ReadOnlySpan<int> thR1,
        ReadOnlySpan<int> thPick,
        int idx,
        int good,
        ReadOnlySpan<int> forbidden,
        int forbiddenCount)
    {
        if (idx >= thR0.Length)
        {
            return Matching(curMasks.Slice(0, curCount), curCount - 1, 0);
        }

        int r0 = thR0[idx];
        int r1 = thR1[idx];
        int pickMode = thPick[idx];

        Span<int> nextRoles = stackalloc int[curCount + 1];
        Span<int> nextMasks = stackalloc int[curCount + 1];
        Span<int> nextForbidden = stackalloc int[forbiddenCount + 1];

        for (int choice = 0; choice < 2; choice++)
        {
            if (pickMode == 1 && choice != 0)
            {
                continue;
            }
            if (pickMode == 2 && choice != 1)
            {
                continue;
            }

            int inRole = choice == 0 ? r0 : r1;
            int outRole = choice == 0 ? r1 : r0;

            bool inIsForbidden = false;
            for (int f = 0; f < forbiddenCount; f++)
            {
                if (forbidden[f] == inRole)
                {
                    inIsForbidden = true;
                    break;
                }
            }
            if (inIsForbidden)
            {
                continue;
            }

            bool outIsAssigned = false;
            for (int a = 0; a < curCount; a++)
            {
                if (curRoles[a] == outRole)
                {
                    outIsAssigned = true;
                    break;
                }
            }
            if (outIsAssigned)
            {
                continue;
            }

            curRoles.Slice(0, curCount).CopyTo(nextRoles);
            curMasks.Slice(0, curCount).CopyTo(nextMasks);
            int nextCount = curCount;
            if (!AssignRole(nextRoles, nextMasks, ref nextCount, inRole, good))
            {
                continue;
            }

            forbidden.Slice(0, forbiddenCount).CopyTo(nextForbidden);
            nextForbidden[forbiddenCount] = outRole;

            if (TownHallMatches(
                nextRoles,
                nextMasks,
                nextCount,
                thR0,
                thR1,
                thPick,
                idx + 1,
                good,
                nextForbidden,
                forbiddenCount + 1))
            {
                return true;
            }
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    /// Whether someone else's role already pins `person`, so they can't also be `roleId`.
    private static bool RoleHeldByOther(ReadOnlySpan<int> roles, ReadOnlySpan<int> masks, int roleId, int person)
    {
        if (person < 0)
        {
            return true;
        }
        int bit = 1 << person;
        for (int i = 0; i < roles.Length; i++)
        {
            if (roles[i] == roleId)
            {
                if ((masks[i] & bit) == 0)
                {
                    return true;
                }
            }
            else if (masks[i] == bit)
            {
                return true;
            }
        }
        return false;
    }

    /// How likely an honest Archivist names this Minion role on a pair holding the Marked and no
    /// Minion with that role, against a pair holding the Minion itself (sim/roles/archivist.gd).
    /// With k Minions, the Marked joins the pick pool when it registers evil (p): picked p/(k+1)
    /// of the time, where a real Minion is picked (1-p)/k + p/(k+1). Picked, the Marked names a
    /// real Minion's role with chance c (this role, 1 in k, if a Minion can hold it), and
    /// otherwise any of the script's S Minion roles.
    private static double ArchivistMarkedWeight(int minions, int readRoleId, Span<int> roles, Span<int> masks, int count,
        int scriptMinionCount, double p, double c)
    {
        int k = System.Numerics.BitOperations.PopCount((uint)minions);
        double scriptShare = scriptMinionCount > 0 ? 1.0 / scriptMinionCount : 0.0;
        if (k == 0)
        {
            return p * scriptShare;
        }
        int holders = minions;
        for (int i = 0; i < count; i++)
        {
            if (roles[i] == readRoleId)
            {
                holders &= masks[i];
                break;
            }
        }
        double roleShare = (holders != 0 ? c / k : 0.0) + (1.0 - c) * scriptShare;
        double picked = p / (k + 1);
        double realPicked = (1.0 - p) / k + picked;
        return picked * roleShare / realPicked;
    }

    /// Today's Demon was dealt the Scion, and one of `followed`, hanged since, was the Demon before them.
    private static bool TookOver(Span<int> roles, Span<int> masks, ref int count, int demon, int followed) =>
        AssignRole(roles, masks, ref count, RoleScion, 1 << demon) && AssignRole(roles, masks, ref count, RoleDemon, followed);

    private static bool AssignRole(Span<int> roles, Span<int> masks, ref int count, int roleId, int candidates)
    {
        for (int i = 0; i < count; i++)
        {
            if (roles[i] == roleId)
            {
                candidates &= masks[i];
                masks[i] = candidates;
                return candidates != 0;
            }
        }
        roles[count] = roleId;
        masks[count] = candidates;
        count++;
        return candidates != 0;
    }

    private static bool Matching(ReadOnlySpan<int> masks, int idx, int occupied)
    {
        if (idx < 0)
        {
            return true;
        }
        int available = masks[idx] & ~occupied;
        while (available != 0)
        {
            int bit = available & -available;
            if (Matching(masks, idx - 1, occupied | bit))
            {
                return true;
            }
            available &= ~bit;
        }
        return false;
    }

    public static double[] BluffWeightsSimple(long[] packedWorlds, int[] declaredBits, double bluffWeight)
    {
        int uLen = packedWorlds.Length;
        double[] outWeights = new double[uLen];
        int dLen = declaredBits.Length;
        for (int w = 0; w < uLen; w++)
        {
            int evil = new WorldEntry(packedWorlds[w]).Evil;
            double weight = 1.0;
            for (int d = 0; d < dLen; d++)
            {
                if ((evil & declaredBits[d]) != 0)
                {
                    weight *= bluffWeight;
                }
            }
            outWeights[w] = weight;
        }
        return outWeights;
    }

    public static double[] BluffWeightsTemporal(
        long[] packedWorlds,
        int[] whoIndices,
        double[] hearingWeights,
        int[] stmtTicks,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        double bluffWeight)
    {
        int dLen = whoIndices.Length;
        double[] factors = new double[dLen];
        for (int d = 0; d < dLen; d++)
        {
            factors[d] = SolverBridge.GodotLerpf(1.0, bluffWeight, hearingWeights[d]);
        }
        return BluffWeightsFactors(packedWorlds, whoIndices, factors, stmtTicks, Array.Empty<int>(), hasCurse, curseFrom, curseUntil);
    }

    /// Each declaration's own factor on the worlds where its declarer was evil when they spoke
    /// (BluffWeightsTemporal's, and a claimed burden's: role_constraints.gd burden_claim_factors).
    /// `passers`: who passed on a gift declared only second-hand (PassersEvil; 0 for the reader's own word),
    /// or empty. Where they're all evil it was never declared (Codex on #1376).
    public static double[] BluffWeightsFactors(
        long[] packedWorlds,
        int[] whoIndices,
        double[] factors,
        int[] stmtTicks,
        int[] passers,
        bool hasCurse,
        int curseFrom,
        int curseUntil)
    {
        int dLen = whoIndices.Length;
        int uLen = packedWorlds.Length;
        double[] outWeights = new double[uLen];
        for (int i = 0; i < uLen; i++)
        {
            var world = new WorldEntry(packedWorlds[i]);
            bool converted = world.HasConverted;
            int convIdx = world.ConvertedRaw;
            int evil = world.Evil;
            double weight = 1.0;
            for (int d = 0; d < dLen; d++)
            {
                int j = whoIndices[d];
                if (j < 0)
                {
                    continue;
                }
                bool isEvilThen = ((evil & (1 << j)) != 0)
                    || (converted && convIdx == j && hasCurse && stmtTicks[d] >= curseFrom && stmtTicks[d] < curseUntil);
                if (isEvilThen && !(d < passers.Length && PassersEvil(passers[d], evil, converted ? convIdx : -1)))
                {
                    weight *= factors[d];
                }
            }
            outWeights[i] = weight;
        }
        return outWeights;
    }

    private static void PatchReportToClaim(int[] cardInts, int cardIdx, int forbiddenBurdens)
    {
        int off = cardIdx * CardStride;
        cardInts[off] = KindClaim;
        cardInts[off + 1] &= FlagQuoted | FlagInferred | FlagHasRelaySource | FlagRelayAliveAtNight | FlagContentOnly | FlagOmenWindow;
        cardInts[off + 10] = -1;
        cardInts[off + 11] = 0;
        cardInts[off + 13] = forbiddenBurdens;
        for (int j = 14; j < SlotPassers; j++)
        {
            cardInts[off + j] = 0;
        }
    }

    private static byte[] EvalDeclTable(
        long[] packedWorlds,
        long[] coarseMasks,
        int[] headerInts,
        int[] publicRolesInts,
        int[] forcedLampIndices,
        int[] declCardInts,
        int baseCardCount,
        int[] relayMediumSourceIndices,
        int[] declForbidden,
        bool live,
        bool viewIsEmpty,
        bool hasCurse,
        int curseFrom,
        int curseUntil)
    {
        int uLen = packedWorlds.Length;
        byte[] outDecl = new byte[uLen];
        bool hasForbidden = declForbidden.Length > 0;
        var memo = new Dictionary<long, double>(Math.Min(uLen, 256));
        for (int i = 0; i < uLen; i++)
        {
            var world = new WorldEntry(packedWorlds[i]);
            if (hasForbidden && HasForbiddenPair(world, declForbidden, live, viewIsEmpty, hasCurse, curseFrom, curseUntil))
            {
                outDecl[i] = 0;
                continue;
            }
            long mask = coarseMasks[i];
            if (!memo.TryGetValue(mask, out double w))
            {
                w = FitsViewSingle(world, headerInts, publicRolesInts, forcedLampIndices, declCardInts, baseCardCount, relayMediumSourceIndices);
                memo[mask] = w;
            }
            outDecl[i] = w > 0.0 ? (byte)1 : (byte)0;
        }
        return outDecl;
    }

    /// <summary>
    /// Evaluates N single-report-to-claim swaps over the same packed world subset in one call,
    /// sharing CoarseMask computation and declaration-only fallback tables across all swaps
    /// (case 58715 part 2; zero drift). Matches CaseEval._doubted_role_fits + _personal_fits + _fits_over.
    /// </summary>
    public static double[] FitsWeightsBatch(
        long[] packedWorlds,
        int[] baseHeader,
        int[] basePubRoles,
        int[] forcedLampIndices,
        int[] baseCardInts,
        int hasPersonal,
        int[] persHeader,
        int[] persPubRoles,
        int[] reportCardIndices,
        int[] reportForbidden,
        int[] swapCardIndices,
        int[] swapForbidden,
        double defaultErr,
        double[] wAll,
        double[] rsWeights,
        int[] mcCardSpecs,
        int[] mcCardIndices,
        int[] mcBlockMasks,
        double mcMarkedEvilChance,
        int mcSelfIdx,
        double[] cfWeights)
    {
        int uLen = packedWorlds.Length;
        int nSwaps = swapCardIndices.Length;
        double[] outFlat = new double[nSwaps * uLen];
        if (uLen == 0 || nSwaps == 0)
        {
            return outFlat;
        }

        int peopleCount = baseHeader[0];
        bool live = baseHeader[1] != 0;
        bool viewIsEmpty = baseHeader[2] != 0;
        bool hasCurse = baseHeader[3] != 0;
        int curseFrom = baseHeader[5];
        int curseUntil = baseHeader[6];
        int markedMask = baseHeader[12];
        int mediumsMask = baseHeader[13];
        int baseCardCount = baseCardInts.Length / CardStride;
        bool hasWAll = wAll.Length == uLen;
        bool hasRs = rsWeights.Length == uLen;
        int nMcCards = mcCardSpecs.Length / 7;
        bool hasMc = nMcCards > 0;
        bool hasCf = cfWeights.Length == uLen;
        bool doPersonal = hasPersonal != 0;

        double[]? neutralMcAll = null;
        double[]? persMcAll = null;
        bool hasOwnMc = false;
        if (hasMc)
        {
            neutralMcAll = MarkedCountWeightsFiltered(packedWorlds, mcCardSpecs, mcBlockMasks, mcMarkedEvilChance, null, -1, -1);
            if (doPersonal && mcSelfIdx >= 0)
            {
                for (int c = 0; c < nMcCards; c++)
                {
                    int off = c * 7;
                    if (mcCardSpecs[off + 1] == mcSelfIdx && (mcCardSpecs[off + 2] & 8) != 0)
                    {
                        hasOwnMc = true;
                        break;
                    }
                }
            }
            persMcAll = hasOwnMc
                ? MarkedCountWeightsFiltered(packedWorlds, mcCardSpecs, mcBlockMasks, mcMarkedEvilChance, null, -1, mcSelfIdx)
                : neutralMcAll;
        }

        var relayList = new List<int>(4);
        for (int c = 0; c < baseCardCount; c++)
        {
            int flags = baseCardInts[c * CardStride + 1];
            if ((flags & FlagHasRelaySource) != 0 && (flags & FlagQuoted) == 0)
            {
                relayList.Add(baseCardInts[c * CardStride + 6]);
            }
        }
        int[] relayMediumSourceIndices = relayList.Count > 0 ? relayList.ToArray() : Array.Empty<int>();

        long[] coarseMasks = new long[uLen];
        for (int i = 0; i < uLen; i++)
        {
            coarseMasks[i] = CoarseMask(peopleCount, new WorldEntry(packedWorlds[i]), markedMask, mediumsMask);
        }

        byte[]? declNeutral = null;
        byte[]? declPers = null;
        if (live && reportCardIndices.Length > 0)
        {
            int[] declCardInts = (int[])baseCardInts.Clone();
            for (int r = 0; r < reportCardIndices.Length; r++)
            {
                PatchReportToClaim(declCardInts, reportCardIndices[r], reportForbidden[r]);
            }
            int[] declForbidden = ExtractForbiddenSpecs(declCardInts, baseCardCount);
            declNeutral = EvalDeclTable(
                packedWorlds, coarseMasks, baseHeader, basePubRoles, forcedLampIndices,
                declCardInts, baseCardCount, relayMediumSourceIndices, declForbidden,
                live, viewIsEmpty, hasCurse, curseFrom, curseUntil);
            if (doPersonal)
            {
                declPers = EvalDeclTable(
                    packedWorlds, coarseMasks, persHeader, persPubRoles, forcedLampIndices,
                    declCardInts, baseCardCount, relayMediumSourceIndices, declForbidden,
                    live, viewIsEmpty, hasCurse, curseFrom, curseUntil);
            }
        }

        void EvalSwap(int s)
        {
            int[] sCards = (int[])baseCardInts.Clone();
            int swapIdx = swapCardIndices[s];
            PatchReportToClaim(sCards, swapIdx, swapForbidden[s]);
            int[] sForbidden = ExtractForbiddenSpecs(sCards, baseCardCount);
            bool hasForbidden = sForbidden.Length > 0;
            bool swapHasReport = reportCardIndices.Length > 1
                || (reportCardIndices.Length == 1 && reportCardIndices[0] != swapIdx);
            int dstOff = s * uLen;

            double[]? sNeutralMc = neutralMcAll;
            double[]? sPersMc = persMcAll;
            if (hasMc)
            {
                bool swapTouchesMc = false;
                for (int c = 0; c < mcCardIndices.Length; c++)
                {
                    if (mcCardIndices[c] == swapIdx)
                    {
                        swapTouchesMc = true;
                        break;
                    }
                }
                if (swapTouchesMc)
                {
                    sNeutralMc = MarkedCountWeightsFiltered(packedWorlds, mcCardSpecs, mcBlockMasks, mcMarkedEvilChance, mcCardIndices, swapIdx, -1);
                    sPersMc = hasOwnMc
                        ? MarkedCountWeightsFiltered(packedWorlds, mcCardSpecs, mcBlockMasks, mcMarkedEvilChance, mcCardIndices, swapIdx, mcSelfIdx)
                        : sNeutralMc;
                }
            }

            var nMemo = new Dictionary<long, double>(Math.Min(uLen, 256));
            var pMemo = doPersonal ? new Dictionary<long, double>(Math.Min(uLen, 256)) : null;
            for (int i = 0; i < uLen; i++)
            {
                var world = new WorldEntry(packedWorlds[i]);
                double w;
                if (hasForbidden && HasForbiddenPair(world, sForbidden, live, viewIsEmpty, hasCurse, curseFrom, curseUntil))
                {
                    w = 0.0;
                }
                else
                {
                    long mask = coarseMasks[i];
                    if (!nMemo.TryGetValue(mask, out w))
                    {
                        w = FitsViewSingle(world, baseHeader, basePubRoles, forcedLampIndices, sCards, baseCardCount, relayMediumSourceIndices);
                        nMemo[mask] = w;
                    }
                }
                if (w == 0.0 && swapHasReport && declNeutral != null && declNeutral[i] != 0)
                {
                    w = defaultErr;
                }
                if (w > 0.0 && hasRs) w *= rsWeights[i];
                if (w > 0.0 && sNeutralMc != null) w *= sNeutralMc[i];
                if (w > 0.0 && hasCf) w *= cfWeights[i];
                double wMult = hasWAll ? wAll[i] : 1.0;
                double neutralVal = w * wMult;
                if (!doPersonal)
                {
                    outFlat[dstOff + i] = neutralVal;
                }
                else if (neutralVal > 0.0)
                {
                    double pw;
                    if (hasForbidden && HasForbiddenPair(world, sForbidden, live, viewIsEmpty, hasCurse, curseFrom, curseUntil))
                    {
                        pw = 0.0;
                    }
                    else
                    {
                        long mask = coarseMasks[i];
                        if (!pMemo!.TryGetValue(mask, out pw))
                        {
                            pw = FitsViewSingle(world, persHeader, persPubRoles, forcedLampIndices, sCards, baseCardCount, relayMediumSourceIndices);
                            pMemo[mask] = pw;
                        }
                    }
                    if (pw == 0.0 && swapHasReport && declPers != null && declPers[i] != 0)
                    {
                        pw = defaultErr;
                    }
                    if (pw > 0.0 && hasRs) pw *= rsWeights[i];
                    if (pw > 0.0 && sPersMc != null) pw *= sPersMc[i];
                    if (pw > 0.0 && hasCf) pw *= cfWeights[i];
                    outFlat[dstOff + i] = pw * wMult;
                }
            }
        }

        if (nSwaps >= 2)
        {
            System.Threading.Tasks.Parallel.For(0, nSwaps, EvalSwap);
        }
        else
        {
            EvalSwap(0);
        }
        return outFlat;
    }
}

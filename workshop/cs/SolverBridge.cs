using System;
using System.Runtime.CompilerServices;
using Godot;

namespace Demonologist.Workshop;

public partial class SolverBridge : RefCounted
{
    private static long _contextEpoch = 0;
    private static long _movementEpoch = 0;

    // Transient buffers for multi-array CompileOwnCounts unpack without extra allocations:
    private static int[] _lastOwnOf = Array.Empty<int>();
    private static byte[] _lastOwnFlatCodes = Array.Empty<byte>();
    private static double[] _lastOwnCounts = Array.Empty<double>();
    private static double[] _lastOwnWeights = Array.Empty<double>();

    /// <summary>
    /// Called atomically from workshop/caches.gd :: WorkshopCaches.clear_all()
    /// so C# context state never leaks across Game.new_case() runs.
    /// </summary>
    public static void ClearContext()
    {
        _contextEpoch++;
        _movementEpoch++;
        _lastOwnOf = Array.Empty<int>();
        _lastOwnFlatCodes = Array.Empty<byte>();
        _lastOwnCounts = Array.Empty<double>();
        _lastOwnWeights = Array.Empty<double>();
        SolverContext.Clear();
        // Return large freed 10-NPC LOH arrays to the OS between cases without penalizing small unit tests.
        if (GC.GetTotalMemory(false) > 64L * 1024 * 1024)
        {
            System.Runtime.GCSettings.LargeObjectHeapCompactionMode =
                System.Runtime.GCLargeObjectHeapCompactionMode.CompactOnce;
            GC.Collect(2, GCCollectionMode.Forced, true, true);
        }
    }

    public static long GetContextEpoch() => _contextEpoch;
    public static long GetMovementEpoch() => _movementEpoch;
    public static int GetCachedUniverseCount() => SolverContext.CachedUniverseCount;
    public static int GetRegisteredHandleCount() => SolverContext.RegisteredHandleCount;
    public static int GetRegisteredMovementFactorCount() => SolverContext.RegisteredMovementFactorCount;
    public static int GetRegisteredCompiledCaseCount() => SolverContext.RegisteredCompiledCaseCount;
    public static void LiveSetNightSliceCacheEnabled(bool enabled) => SolverContext.NightSliceCacheEnabled = enabled;
    public static long[] LiveGetNightSliceCacheStats() => SolverContext.GetNightSliceCacheStats();
    public static int GetWorldEntryByteSize() => Unsafe.SizeOf<WorldEntry>();
    public static double GetGdFloor1e30() => SolverContext.GdFloor1e30;

    /// <summary>
    /// Diagnostic memory snapshot: [gc_before_collect, gc_after_collect, working_set,
    /// packed_universes, movement_factors, compiled_cases, cached_universes].
    /// </summary>
    public static long[] GetMemoryStats(bool forceGc = false)
    {
        long before = GC.GetTotalMemory(false);
        long after = forceGc ? GC.GetTotalMemory(true) : before;
        return new long[]
        {
            before,
            after,
            System.Environment.WorkingSet,
            SolverContext.RegisteredHandleCount,
            SolverContext.RegisteredMovementFactorCount,
            SolverContext.RegisteredCompiledCaseCount,
            SolverContext.CachedUniverseCount,
        };
    }

    // --- Handle-Based Universe Arena (Eliminates Per-Call World Repacking) ---

    public static int LookupPackedUniverseHandle(string key) =>
        SolverContext.LookupPackedUniverseHandle(key);

    public static int RegisterPackedUniverse(string key, long[] packedWorlds) =>
        SolverContext.RegisterPackedUniverse(key, packedWorlds);

    public static int RegisterIndexedSubUniverse(string subKey, int baseHandle, int[] indices) =>
        SolverContext.RegisterIndexedSubUniverse(subKey, baseHandle, indices);

    public static void ClearCompiledCases() =>
        SolverContext.ClearCompiledCases();

    public static void ClearMovementFactors()
    {
        _movementEpoch++;
        SolverContext.ClearMovementFactors();
    }

    // --- Bit-Exact Numerical Helpers (Slice C0 / C0b Math Audit) ---

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static double GodotRound(double x) =>
        Math.Round(x, MidpointRounding.AwayFromZero);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static double GodotSnappedf(double value, double step) =>
        step != 0.0 ? Math.Floor(value / step + 0.5) * step : value;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static double GodotLerpf(double from, double to, double weight) =>
        from + (to - from) * weight;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static double GodotExp(double x) => Math.Exp(x);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static double GodotLog(double x) => Math.Log(x);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static double GodotPow(double x, double y) => Math.Pow(x, y);

    public static double[] EvalMathBatch(int[] ops, double[] xs, double[] ys)
    {
        int n = ops.Length;
        double[] outBuf = new double[n];
        for (int i = 0; i < n; i++)
        {
            outBuf[i] = ops[i] switch
            {
                0 => GodotRound(xs[i]),
                1 => GodotSnappedf(xs[i], ys[i]),
                2 => GodotExp(xs[i]),
                3 => GodotLog(xs[i]),
                4 => GodotPow(xs[i], ys[i]),
                5 => GodotLerpf(1.0, xs[i], ys[i]),
                _ => double.NaN
            };
        }
        return outBuf;
    }

    public static double[] EvalLerpfBatch(double[] froms, double[] tos, double[] weights)
    {
        int n = froms.Length;
        double[] outBuf = new double[n];
        for (int i = 0; i < n; i++)
        {
            outBuf[i] = GodotLerpf(froms[i], tos[i], weights[i]);
        }
        return outBuf;
    }

    // --- 0-ULP Buffer Comparator (used by tools/test_csharp_slice_c0.gd math audit) ---

    public static int VerifyFloat64Buffer(string fnName, double[] gd, double[] cs, double tol = 0.0)
    {
        if (gd.Length != cs.Length)
        {
            GD.PushError($"[SolverBridge.VERIFY] {fnName}: length mismatch gd={gd.Length} cs={cs.Length}");
            return 0;
        }
        for (int i = 0; i < gd.Length; i++)
        {
            double a = gd[i];
            double b = cs[i];
            bool match = tol == 0.0
                ? BitConverter.DoubleToInt64Bits(a) == BitConverter.DoubleToInt64Bits(b)
                : Math.Abs(a - b) <= tol;
            if (!match)
            {
                long ulp = Math.Abs(BitConverter.DoubleToInt64Bits(a) - BitConverter.DoubleToInt64Bits(b));
                GD.PushError($"[SolverBridge.VERIFY] {fnName}[{i}]: gd={a:G17} cs={b:G17} diff={Math.Abs(a - b):E3} ulp={ulp}");
                return i;
            }
        }
        return -1;
    }

    // --- Slice C1: WorldDomain Entry Points ---

    public static long[] DomainEnumerateWorlds(int n, int evilCount, string[] modifiers, bool identities) =>
        WorldDomainKernel.EnumerateWorlds(n, evilCount, modifiers, identities);

    public static long DomainWorldKey(int n, long packedWorld) =>
        WorldDomainKernel.ComputeKey(n, new WorldEntry(packedWorld));

    public static long[] DomainWorldKeys(int n, long[] packedWorlds) =>
        WorldDomainKernel.ComputeKeys(n, packedWorlds);

    public static bool DomainClaimsCompatible(
        int[] kindCodes,
        byte[] flags,
        string[] sources,
        string[] roles,
        bool hasSelf,
        string selfId,
        bool hasOwnRole,
        string ownRole) =>
        WorldDomainKernel.ClaimsCompatible(kindCodes, flags, sources, roles, hasSelf, selfId, hasOwnRole, ownRole);

    public static bool DomainHealthy(long packedWorld, int personIndex) =>
        WorldDomainKernel.Healthy(packedWorld, personIndex);

    public static byte[] DomainHealthyTable(long[] packedWorlds, int personIndex) =>
        WorldDomainKernel.HealthyTable(packedWorlds, personIndex);

    public static bool DomainGiftTime(
        string roleId,
        string align,
        bool eveningOrNight,
        bool isDay,
        bool firstNight,
        int minGiftDay,
        int obsDay,
        string obsPhase) =>
        WorldDomainKernel.GiftTime(roleId, align, eveningOrNight, isDay, firstNight, minGiftDay, obsDay, obsPhase);

    public static bool DomainRumor(
        long packedWorld,
        string worldModifier,
        int sourceIdx,
        string secret,
        int pairMask,
        bool hasAnsPos,
        int ansMask) =>
        WorldDomainKernel.Rumor(packedWorld, worldModifier, sourceIdx, secret, pairMask, hasAnsPos, ansMask);

    // --- Slice C1: RoleConstraints Entry Points (Direct & Handle-Backed) ---

    public static long RoleCoarseMask(int people, long packedWorld, int markedMask, int mediums) =>
        RoleConstraintsKernel.CoarseMask(people, new WorldEntry(packedWorld), markedMask, mediums);

    public static long[] RoleCoarseMasks(int people, long[] packedWorlds, int markedMask, int mediums) =>
        RoleConstraintsKernel.CoarseMasks(people, packedWorlds, markedMask, mediums);

    public static long[] RoleCoarseMasksByHandle(
        int people,
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int markedMask,
        int mediums) =>
        RoleConstraintsKernel.CoarseMasks(
            people, SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds), markedMask, mediums);

    public static double RoleSeerRhWeight(int candidatesMask, int demon, int marked, int[] readingInts) =>
        RoleConstraintsKernel.SeerRhWeight(candidatesMask, demon, marked, readingInts);

    public static double[] RoleFitsWeights(
        long[] packedWorlds,
        int[] headerInts,
        int[] publicRolesInts,
        int[] forcedLampIndices,
        int[] cardInts) =>
        RoleConstraintsKernel.FitsWeights(packedWorlds, headerInts, publicRolesInts, forcedLampIndices, cardInts);

    public static double[] RoleFitsWeightsByHandle(
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int[] headerInts,
        int[] publicRolesInts,
        int[] forcedLampIndices,
        int[] cardInts) =>
        RoleConstraintsKernel.FitsWeights(
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds),
            headerInts, publicRolesInts, forcedLampIndices, cardInts);


    /// <summary>
    /// Injects every sim/tuning.gd constant used by C# kernels (single source of truth).
    /// Fails loudly on NaN/Infinity; kernels throw InvalidOperationException if read unconfigured.
    /// </summary>
    public static void ConfigureTuning(
        double markedCheckChance,
        double vigilMiss,
        double walkerClaimGift,
        double walkerClaimHome,
        double stayHomeWalk,
        double monitorBrokenWalkedChance,
        double ownFaceExcuseMax)
    {
        RoleConstraintsKernel.MarkedCheckChance = markedCheckChance;
        LiveActivityKernel.ConfigureTuning(vigilMiss, walkerClaimGift, walkerClaimHome, stayHomeWalk, monitorBrokenWalkedChance, ownFaceExcuseMax);
    }

    public static bool IsTuningConfigured() =>
        RoleConstraintsKernel.IsTuningConfigured && LiveActivityKernel.IsTuningConfigured;

    public static Godot.Collections.Dictionary GetConfiguredTuning() => new()
    {
        ["marked_check_chance"] = RoleConstraintsKernel.MarkedCheckChance,
        ["vigil_miss"] = LiveActivityKernel.VigilMiss,
        ["walker_claim_gift"] = LiveActivityKernel.WalkerClaimGift,
        ["walker_claim_home"] = LiveActivityKernel.WalkerClaimHome,
        ["stay_home_walk"] = LiveActivityKernel.StayHomeWalk,
        ["monitor_broken_walked_chance"] = LiveActivityKernel.MonitorBrokenWalkedChance,
        ["own_face_excuse_max"] = LiveActivityKernel.OwnFaceExcuseMax,
    };

    public static Godot.Collections.Dictionary GetModifierCodes() => new()
    {
        ["delusional"] = WorldEntry.ModDelusional,
        ["marked"] = WorldEntry.ModMarked,
        ["ill_omened"] = WorldEntry.ModIllOmened,
        ["unrequited"] = WorldEntry.ModUnrequited,
    };

    /// <summary>
    /// Self-test for the fail-loud tuning guard: verifies unconfigured reads throw
    /// InvalidOperationException and non-finite inputs throw ArgumentOutOfRangeException,
    /// then restores the previously configured values.
    /// </summary>
    public static bool VerifyTuningFailLoud()
    {
        double savedMarkedCheck = RoleConstraintsKernel.MarkedCheckChance;
        double savedVigil = LiveActivityKernel.VigilMiss;
        double savedGift = LiveActivityKernel.WalkerClaimGift;
        double savedHome = LiveActivityKernel.WalkerClaimHome;
        double savedStay = LiveActivityKernel.StayHomeWalk;
        double savedMonitorBroken = LiveActivityKernel.MonitorBrokenWalkedChance;
        double savedOwnFaceExcuseMax = LiveActivityKernel.OwnFaceExcuseMax;
        try
        {
            RoleConstraintsKernel.ClearTuningForTest();
            LiveActivityKernel.ClearTuningForTest();
            if (IsTuningConfigured()) return false;

            bool threwMarkedCheck = false;
            try { _ = RoleConstraintsKernel.MarkedCheckChance; }
            catch (InvalidOperationException) { threwMarkedCheck = true; }

            bool threwVigil = false;
            try { _ = LiveActivityKernel.VigilMiss; }
            catch (InvalidOperationException) { threwVigil = true; }

            bool threwGift = false;
            try { _ = LiveActivityKernel.WalkerClaimGift; }
            catch (InvalidOperationException) { threwGift = true; }

            bool threwMonitor = false;
            try { _ = LiveActivityKernel.MonitorBrokenWalkedChance; }
            catch (InvalidOperationException) { threwMonitor = true; }

            bool threwOwnFace = false;
            try { _ = LiveActivityKernel.OwnFaceExcuseMax; }
            catch (InvalidOperationException) { threwOwnFace = true; }

            bool threwNan = false;
            try { ConfigureTuning(double.NaN, savedVigil, savedGift, savedHome, savedStay, savedMonitorBroken, savedOwnFaceExcuseMax); }
            catch (ArgumentOutOfRangeException) { threwNan = true; }

            bool threwInf = false;
            try { ConfigureTuning(savedMarkedCheck, double.PositiveInfinity, savedGift, savedHome, savedStay, savedMonitorBroken, savedOwnFaceExcuseMax); }
            catch (ArgumentOutOfRangeException) { threwInf = true; }

            bool threwOwnFaceNan = false;
            try { ConfigureTuning(savedMarkedCheck, savedVigil, savedGift, savedHome, savedStay, savedMonitorBroken, double.NaN); }
            catch (ArgumentOutOfRangeException) { threwOwnFaceNan = true; }

            return threwMarkedCheck && threwVigil && threwGift && threwMonitor && threwOwnFace && threwNan && threwInf && threwOwnFaceNan;
        }
        finally
        {
            ConfigureTuning(savedMarkedCheck, savedVigil, savedGift, savedHome, savedStay, savedMonitorBroken, savedOwnFaceExcuseMax);
        }
    }

    public static int GetUniverseSize(int handle) =>
        SolverContext.GetUniverseSize(handle);

    public static int RoleCreateMemo() =>
        SolverContext.CreateRoleConstraintMemo();

    public static void RoleClearMemos() =>
        SolverContext.ClearRoleConstraintMemos();

    public static double[] RoleTryLookupMemoByHandle(
        int memoSlot,
        int people,
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int markedMask,
        int mediums) =>
        RoleConstraintsKernel.TryLookupMemo(
            memoSlot,
            people,
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds),
            markedMask,
            mediums);

    public static double[] RoleFitsWeightsMemoByHandle(
        int memoSlot,
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int[] headerInts,
        int[] publicRolesInts,
        int[] forcedLampIndices,
        int[] cardInts) =>
        RoleConstraintsKernel.FitsWeights(
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds),
            headerInts, publicRolesInts, forcedLampIndices, cardInts, memoSlot);

    public static double[] RoleFitsWeightsBatch(
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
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
        double[] cfWeights) =>
        RoleConstraintsKernel.FitsWeightsBatch(
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds),
            baseHeader, basePubRoles, forcedLampIndices, baseCardInts,
            hasPersonal, persHeader, persPubRoles,
            reportCardIndices, reportForbidden, swapCardIndices, swapForbidden,
            defaultErr, wAll, rsWeights, mcCardSpecs, mcCardIndices, mcBlockMasks, mcMarkedEvilChance, mcSelfIdx, cfWeights);

    public static byte[] RoleFitsTable(
        long[] packedWorlds,
        int[] headerInts,
        int[] publicRolesInts,
        int[] forcedLampIndices,
        int[] cardInts) =>
        RoleConstraintsKernel.FitsTable(packedWorlds, headerInts, publicRolesInts, forcedLampIndices, cardInts);

    public static double[] RoleMarkedCountWeightsByHandle(
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int[] cardSpecs,
        int[] blockMasks,
        double markedEvilChance) =>
        RoleConstraintsKernel.MarkedCountWeights(
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds),
            cardSpecs, blockMasks, markedEvilChance);

    public static double[] RoleConfessorForgotWeightsByHandle(
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int[] cardSpecs,
        double[] sharesBuf,
        double markedEvilChance) =>
        RoleConstraintsKernel.ConfessorForgotWeights(
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds),
            cardSpecs, sharesBuf, markedEvilChance);

    public static double[] RoleRelayedSeerWeightsByHandle(
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int[] cardSpecs,
        int allMask,
        double defaultErr) =>
        RoleConstraintsKernel.RelayedSeerWeights(
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds),
            cardSpecs, allMask, defaultErr);

    public static double[] RoleBluffWeightsSimple(long[] packedWorlds, int[] declaredBits, double bluffWeight) =>
        RoleConstraintsKernel.BluffWeightsSimple(packedWorlds, declaredBits, bluffWeight);

    public static double[] RoleBluffWeightsSimpleByHandle(
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int[] declaredBits,
        double bluffWeight) =>
        RoleConstraintsKernel.BluffWeightsSimple(
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds), declaredBits, bluffWeight);

    public static double[] RoleBluffWeightsTemporal(
        long[] packedWorlds,
        int[] whoIndices,
        double[] hearingWeights,
        int[] stmtTicks,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        double bluffWeight) =>
        RoleConstraintsKernel.BluffWeightsTemporal(
            packedWorlds, whoIndices, hearingWeights, stmtTicks, hasCurse, curseFrom, curseUntil, bluffWeight);

    public static double[] RoleBluffWeightsFactorsByHandle(
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int[] whoIndices,
        double[] factors,
        int[] stmtTicks,
        int[] passers,
        bool hasCurse,
        int curseFrom,
        int curseUntil) =>
        RoleConstraintsKernel.BluffWeightsFactors(
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds),
            whoIndices, factors, stmtTicks, passers, hasCurse, curseFrom, curseUntil);

    public static double[] RoleBluffWeightsTemporalByHandle(
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int[] whoIndices,
        double[] hearingWeights,
        int[] stmtTicks,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        double bluffWeight) =>
        RoleConstraintsKernel.BluffWeightsTemporal(
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds),
            whoIndices, hearingWeights, stmtTicks, hasCurse, curseFrom, curseUntil, bluffWeight);

    // --- Slice C2: LiveActivity Entry Points ---

    public static int[] LiveEvaluateRoutes(
        int[] headerInts,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] ownOutingsInts,
        int[] cardInts,
        double[] cardDoubles) =>
        LiveActivityKernel.EvaluateRoutes(
            headerInts, personHomes, personDeathBeforeNight, ownOutingsInts, cardInts, cardDoubles);

    public static double LiveSingleLikelihood(
        int personIdx,
        int alignCode,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles) =>
        LiveActivityKernel.ComputeSingleLikelihood(
            personIdx, alignCode, personHomes, personDeathBeforeNight, demonAttackEvents,
            hasCurse, curseFrom, curseUntil, cardInts, cardDoubles);

    public static double[] LiveAllProfiles(
        bool includeConverted,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles)
    {
        var key = new SolverContext.ProfileCacheKey(
            includeConverted, personHomes, personDeathBeforeNight, demonAttackEvents,
            hasCurse, curseFrom, curseUntil, cardInts, cardDoubles);
        if (SolverContext.TryGetLiveProfiles(in key, out double[] cached))
        {
            return cached;
        }
        double[] result = LiveActivityKernel.ComputeAllProfiles(
            includeConverted, personHomes, personDeathBeforeNight, demonAttackEvents,
            hasCurse, curseFrom, curseUntil, cardInts, cardDoubles);
        SolverContext.StoreLiveProfiles(in key, result);
        return result;
    }

    public static double[] LiveProfilesForMask(
        bool includeConverted,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles,
        int personMask)
    {
        var key = new SolverContext.ProfileCacheKey(
            includeConverted, personHomes, personDeathBeforeNight, demonAttackEvents,
            hasCurse, curseFrom, curseUntil, cardInts, cardDoubles);
        if (SolverContext.TryGetLiveProfiles(in key, out double[] cached))
        {
            return cached;
        }
        // Never store partial masked arrays in SolverContext's full-profile cache.
        return LiveActivityKernel.ComputeAllProfilesForMask(
            includeConverted, personHomes, personDeathBeforeNight, demonAttackEvents,
            hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, personMask);
    }

    public static double LiveCrossingProbability(
        int personIdx,
        int night,
        int alignCode,
        int sceneBlockCode,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles) =>
        LiveActivityKernel.ComputeCrossingProbability(
            personIdx, night, alignCode, sceneBlockCode, personHomes, personDeathBeforeNight,
            demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles);

    public static double[] LiveSceneCrossings(
        int night,
        int sceneBlockCode,
        bool includeConverted,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles) =>
        LiveActivityKernel.ComputeSceneCrossings(
            night, sceneBlockCode, includeConverted, personHomes, personDeathBeforeNight,
            demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles);

    public static int CaseEvalRegisterPresenceWeights(double[] weights) =>
        SolverContext.RegisterPresenceWeights(weights);

    /// <summary>The Augur's reading chance in one world, for the GD/C# parity suite (test_augur_rework).</summary>
    public static double CaseEvalAugurWorldProb(double[] blob, int srcIdx, int demon, int evil, int marked, int level) =>
        CaseEvalKernel.AugurWorldProb(blob, srcIdx, demon, evil, marked, level);

    public static double[] LiveUnrequitedProfiles(double visitChance, int[] personHomes, int[] personDeathBeforeNight,
        int[] demonAttackEvents, int[] cardInts, double[] cardDoubles) =>
        LiveActivityKernel.ComputeUnrequitedProfiles(visitChance, personHomes, personDeathBeforeNight, demonAttackEvents, cardInts, cardDoubles);

    public static double[] LiveUnrequitedProfilesForMask(double visitChance, int[] personHomes, int[] personDeathBeforeNight,
        int[] demonAttackEvents, int[] cardInts, double[] cardDoubles, int personMask) =>
        LiveActivityKernel.ComputeUnrequitedProfilesForMask(visitChance, personHomes, personDeathBeforeNight, demonAttackEvents, cardInts, cardDoubles, personMask);

    public static int LiveRegisterMovementFactor(int[] metaInts, double[] metaDoubles) =>
        LiveActivityKernel.RegisterCompiledFactor(metaInts, metaDoubles);

    public static void LiveAttachContests(int factorHandle, int[] ints, double[] doubles) =>
        LiveActivityKernel.AttachContests(factorHandle, ints, doubles);

    public static double[] LiveComputeManiacVariantsBatch(
        int[] homeNightsList,
        int[] personHomes,
        int[] personDeaths,
        int[] demonEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        double nwErr,
        double goodOwnAlibiOut,
        double stayHomeAlibiOut,
        double faceShare,
        int faceEnds,
        double faceAfterEnd,
        int innocentsMask,
        int[] faceIdleByRole,
        double[] baseCardReportErrs,
        int[] cardMeta,
        int baseCardCount,
        int summonOffset,
        int summonCount,
        int nextIncTok,
        int[] baseInts,
        double[] baseDoubles,
        int[] cardRemoveMask,
        int[] cardCursedMask,
        int[] cardPassers,
        bool delayedDemon,
        int[] guardNights,
        int[] guardTargets,
        int[] altQueries) =>
        LiveActivityKernel.ComputeManiacVariantsBatch(
            homeNightsList, personHomes, personDeaths, demonEvents, hasCurse, curseFrom, curseUntil,
            nwErr, goodOwnAlibiOut, stayHomeAlibiOut,
            faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, baseCardReportErrs, cardMeta,
            baseCardCount, summonOffset, summonCount, nextIncTok, baseInts, baseDoubles,
            cardRemoveMask, cardCursedMask, cardPassers,
            delayedDemon, guardNights, guardTargets, altQueries);

    public static double[] LiveComputeContestBatch(
        bool includeConverted,
        int[] personHomes,
        int[] personDeaths,
        int[] demonEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        double nwErr,
        double goodOwnAlibiOut,
        double stayHomeAlibiOut,
        double faceShare,
        int faceEnds,
        double faceAfterEnd,
        int innocentsMask,
        int[] faceIdleByRole,
        double[] baseCardReportErrs,
        int[] cardMeta,
        int baseCardCount,
        int summonOffset,
        int summonCount,
        int nextIncTok,
        int[] baseInts,
        double[] baseDoubles,
        int[] cardRemoveMask,
        int[] cardCursedMask,
        int[] cardPassers,
        bool delayedDemon,
        int[] guardNights,
        int[] guardTargets,
        int[] altQueries,
        int[] outQueries,
        int[] outPrivCards) =>
        LiveActivityKernel.ComputeContestBatch(
            includeConverted, personHomes, personDeaths, demonEvents, hasCurse, curseFrom, curseUntil,
            nwErr, goodOwnAlibiOut, stayHomeAlibiOut,
            faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, baseCardReportErrs, cardMeta,
            baseCardCount, summonOffset, summonCount, nextIncTok, baseInts, baseDoubles,
            cardRemoveMask, cardCursedMask, cardPassers,
            delayedDemon, guardNights, guardTargets, altQueries, outQueries, outPrivCards);

    public static double[] LiveComputeScionSplitsBatch(
        int[] personHomes,
        int[] personDeaths,
        int[] demonEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        double nwErr,
        double goodOwnAlibiOut,
        double stayHomeAlibiOut,
        double faceShare,
        int faceEnds,
        double faceAfterEnd,
        int innocentsMask,
        int[] faceIdleByRole,
        double[] baseCardReportErrs,
        int[] cardMeta,
        int[] cardNights,
        int baseCardCount,
        int summonCount,
        int[] baseInts,
        double[] baseDoubles,
        bool delayedDemon,
        int[] guardNights,
        int[] guardTargets,
        int[] execDays,
        int[] sceneQueries) =>
        LiveActivityKernel.ComputeScionSplitsBatch(
            personHomes, personDeaths, demonEvents, hasCurse, curseFrom, curseUntil,
            nwErr, goodOwnAlibiOut, stayHomeAlibiOut,
            faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, baseCardReportErrs, cardMeta, cardNights,
            baseCardCount, summonCount, baseInts, baseDoubles,
            delayedDemon, guardNights, guardTargets, execDays, sceneQueries);

    public static double[] LiveScionSplitProfilesForMask(
        int[] personHomes,
        int[] personDeaths,
        int[] demonEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        double nwErr,
        double goodOwnAlibiOut,
        double stayHomeAlibiOut,
        double faceShare,
        int faceEnds,
        double faceAfterEnd,
        int innocentsMask,
        int[] faceIdleByRole,
        double[] baseCardReportErrs,
        int[] cardMeta,
        int[] cardNights,
        int baseCardCount,
        int summonCount,
        int[] baseInts,
        double[] baseDoubles,
        int[] sideExecDays,
        int[] sideIsPre,
        int personMask) =>
        LiveActivityKernel.ComputeScionSplitProfilesForMask(
            personHomes, personDeaths, demonEvents, hasCurse, curseFrom, curseUntil,
            nwErr, goodOwnAlibiOut, stayHomeAlibiOut,
            faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, baseCardReportErrs, cardMeta, cardNights,
            baseCardCount, summonCount, baseInts, baseDoubles,
            sideExecDays, sideIsPre, personMask);

    public static void LiveAttachListMix(int factorHandle, int watcher, double broken, double altScale, bool toldCursed, int nextHandle, int altHandle, int omenMask, int passers) =>
        LiveActivityKernel.AttachListMix(factorHandle, watcher, broken, altScale, toldCursed, nextHandle, altHandle, false, false, omenMask, passers);

    public static void LiveAttachDarkMix(int factorHandle, int nextHandle, int altHandle, int[] ints, double[] doubles) =>
        LiveActivityKernel.AttachDarkMix(factorHandle, nextHandle, altHandle, ints, doubles);

    public static void LiveAttachManiac(int factorHandle, int[] ints, double[] doubles) =>
        LiveActivityKernel.AttachManiac(factorHandle, ints, doubles);

    public static void LiveAttachCountMix(int factorHandle, int watcher, double broken, double altScale, bool toldCursed, int nextHandle, int altHandle, bool soundZero, int omenMask, int passers) =>
        LiveActivityKernel.AttachListMix(factorHandle, watcher, broken, altScale, toldCursed, nextHandle, altHandle, true, soundZero, omenMask, passers);

    public static void LiveAttachGuards(int factorHandle, int[] ints, double[] doubles) =>
        LiveActivityKernel.AttachGuards(factorHandle, ints, doubles);

    public static double[] LiveMonitorCrossings(
        int night,
        int blockCode,
        bool includeConverted,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles,
        int excludeNobodySrc) =>
        LiveActivityKernel.ComputeMonitorCrossings(
            night, blockCode, includeConverted, personHomes, personDeathBeforeNight,
            demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, excludeNobodySrc);

    public static void LiveAttachMonitorTables(int factorHandle, int[] ints, double[] doubles) =>
        LiveActivityKernel.AttachMonitorTables(factorHandle, ints, doubles);

    public static double LiveMonitorWalkedProb(long packedWorld, int factorHandle, int tableIdx, bool dayType) =>
        LiveActivityKernel.MonitorWalkedProbForTest(packedWorld, factorHandle, tableIdx, dayType);

    public static double LiveMonitorWalkedScore(long packedWorld, int factorHandle, bool dayType) =>
        LiveActivityKernel.MonitorWalkedScoreForTest(packedWorld, factorHandle, dayType);

    public static double LiveScoreWorld(long packedWorld, int factorHandle) =>
        LiveActivityKernel.ScoreWorld(packedWorld, factorHandle);

    public static double[] LiveScoreWorldsByHandle(
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int factorHandle) =>
        LiveActivityKernel.ScoreWorlds(
            SolverContext.ResolveWorlds(universeHandle, subsetIndices, fallbackWorlds), factorHandle);

    // --- Slice C3: SolverKernel Entry Points ---

    public static long[] SolverWorldBits(int universeHandle, long[] fallbackWorlds) =>
        SolverKernel.ComputeWorldBitsFlat(universeHandle, fallbackWorlds);

    public static int[] SolverSigGroups(
        int universeHandle,
        long[] fallbackWorlds,
        int nPeople,
        bool isLive) =>
        SolverKernel.ComputeSigGroupsFlat(universeHandle, fallbackWorlds, nPeople, isLive);

    public static byte[] SolverValidTable(
        int universeHandle,
        long[] fallbackWorlds,
        int nPeople,
        bool isLive,
        int cardKindCode,
        bool testimonyOnly,
        int sourceIdx,
        bool giftTimeAndAliveOk,
        bool convEvilAtCheck) =>
        SolverKernel.EvaluateValidTable(
            universeHandle, fallbackWorlds, nPeople, isLive, cardKindCode,
            testimonyOnly, sourceIdx, giftTimeAndAliveOk, convEvilAtCheck);

    public static byte[] SolverReportTable(
        int universeHandle,
        long[] fallbackWorlds,
        int nPeople,
        bool isLive,
        int[] specInts,
        int[] reqMarkedIndices,
        int[] chosenBlockMasks,
        int[] allBlockMasks) =>
        SolverKernel.EvaluateReportTable(
            universeHandle, fallbackWorlds, nPeople, isLive, specInts,
            reqMarkedIndices, chosenBlockMasks, allBlockMasks);

    public static int[] SolverFilterCandidates(
        int universeHandle,
        long[] fallbackWorlds,
        int tableCount,
        byte[] flatTables,
        int mustBeGoodMask,
        int mustBeEvilMask,
        int markedReq,
        int[] posSpecs,
        int[] timedGoodSpecs) =>
        SolverKernel.FilterSolveCandidates(
            universeHandle, fallbackWorlds, tableCount, flatTables,
            mustBeGoodMask, mustBeEvilMask, markedReq, posSpecs, timedGoodSpecs);

    public static int[] SolverFilterPositions(
        int universeHandle,
        int[] subsetIndices,
        long[] fallbackWorlds,
        int mustBeGoodMask,
        int mustBeEvilMask,
        int markedReq,
        int[] posSpecs) =>
        SolverKernel.FilterPositionsSubset(
            universeHandle, subsetIndices, fallbackWorlds,
            mustBeGoodMask, mustBeEvilMask, markedReq, posSpecs);

    public static int[] ReadingFraction(
        int universeHandle,
        int[] refIndices,
        long[] fallbackWorlds,
        int nPeople,
        int sourceIdx,
        bool convAtEpoch,
        byte[] reportTable,
        byte[] roleTable,
        bool compatible) =>
        SolverKernel.ReadingFraction(
            universeHandle, refIndices, fallbackWorlds, nPeople, sourceIdx,
            convAtEpoch, reportTable, roleTable, compatible);

    public static int[] SolverFixtureMovement(
        int nPeople,
        int ownPersonIdx,
        int[] nightSpecs,
        int[] cardSpecs) =>
        SolverKernel.EvaluateFixtureMovement(nPeople, ownPersonIdx, nightSpecs, cardSpecs);

    public static byte[] SolverQuestionTable(
        int universeHandle,
        long[] fallbackWorlds,
        byte[] accepted,
        byte[] roles,
        bool isMisled,
        bool isSeerYes,
        int pairMask,
        bool pairHasMinusOne,
        int sourceIdx,
        bool convEvilAtObs) =>
        SolverKernel.ComputeQuestionTable(
            universeHandle, fallbackWorlds, accepted, roles,
            isMisled, isSeerYes, pairMask, pairHasMinusOne, sourceIdx, convEvilAtObs);

    public static byte[] SolverPremiseMask(
        int universeHandle,
        long[] fallbackWorlds,
        bool isLive,
        int conclTypeCode,
        int targetIdx,
        int secretModCode,
        bool convEvilAtConcl) =>
        SolverKernel.ComputePremiseMask(
            universeHandle, fallbackWorlds, isLive, conclTypeCode,
            targetIdx, secretModCode, convEvilAtConcl);

    public static int SolverUnresolvedMask(long[] packedWorlds, int nPeople) =>
        SolverKernel.ComputeUnresolvedMask(packedWorlds, nPeople);

    // --- Slice C3: CaseEvalKernel Entry Points ---

    public static int[] CaseEvalTeamIndex(
        int universeHandle,
        long[] fallbackWorlds,
        bool currentEpochConvEvil) =>
        CaseEvalKernel.BuildTeamIndexFlat(universeHandle, fallbackWorlds, currentEpochConvEvil);

    public static int CaseEvalCompile(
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
        int[] forbiddenSpecs) =>
        CaseEvalKernel.CompileEquivalenceClasses(
            universeHandle, fallbackWorlds, headerInts, dead, premise,
            flatTables, flatValids, q, qDyn, testTargetSpecs, moveFactorSpecs, moveFactorDoubles, forbiddenSpecs);

    public static int[] CaseEvalGetCompiledInts(int ccHandle) =>
        CaseEvalKernel.GetCompiledCaseInts(ccHandle);

    public static byte[] CaseEvalGetCompiledBytes(int ccHandle) =>
        CaseEvalKernel.GetCompiledCaseBytes(ccHandle);

    public static double[] CaseEvalGetCompiledDoubles(int ccHandle) =>
        CaseEvalKernel.GetCompiledCaseDoubles(ccHandle);

    public static int CaseEvalCompileOwnCounts(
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
        double ownDelusionPrior)
    {
        var (ns, of, flatCodes, counts) = CaseEvalKernel.CompileOwnCountsWeighted(
            ccHandle, fallbackClassOf, nc, kOwn, flatTables, flatValids,
            universeHandle, fallbackWorlds, ownBurdenMe, ownBurdenMod, ownBurdenHiddenMask,
            ownDelusionPrior, out double[] weights);
        _lastOwnOf = of;
        _lastOwnFlatCodes = flatCodes;
        _lastOwnCounts = counts;
        _lastOwnWeights = weights;
        return ns;
    }

    public static double[] CaseEvalGetLastOwnWeights() => _lastOwnWeights;

    /// <summary>The listener's own Delusion weight (CaseEvalKernel.OwnDelusionWeight), for tests.</summary>
    public static double CaseEvalOwnDelusionWeight(int universeHandle, long[] fallbackWorlds, int me, int knownMod, int hiddenMask, double prior) =>
        CaseEvalKernel.OwnDelusionWeight(SolverContext.ResolveWorlds(universeHandle, Array.Empty<int>(), fallbackWorlds), me, knownMod, hiddenMask, prior);

    public static int[] CaseEvalGetLastOwnOf() => _lastOwnOf;
    public static byte[] CaseEvalGetLastOwnFlatCodes() => _lastOwnFlatCodes;
    public static double[] CaseEvalGetLastOwnCounts() => _lastOwnCounts;

    public static double[] CaseEvalTeamPrior(
        int universeHandle,
        long[] fallbackWorlds,
        bool currentEpochConvEvil,
        double[] rawSusp,
        double[] npcTrust,
        int goodMask,
        double priorK) =>
        CaseEvalKernel.ComputeTeamPrior(
            universeHandle, fallbackWorlds, currentEpochConvEvil, rawSusp, npcTrust, goodMask, priorK);

    public static double[] CaseEvalClassLike(
        int ccHandle,
        int ncFallback,
        int kFallback,
        byte[] fallbackStates,
        byte[] fallbackDead,
        double[] fallbackQ,
        double[] errs,
        int skip) =>
        CaseEvalKernel.ComputeClassLike(
            ccHandle, ncFallback, kFallback, fallbackStates, fallbackDead, fallbackQ, errs, skip);

    public static double[] CaseEvalEvaluatePosterior(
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
        double[] postFitsMult) =>
        CaseEvalKernel.EvaluatePosterior(
            ccHandle, universeHandle, fallbackWorlds, evalInts, tuningDoubles,
            teamPrior, fits, fitsBefore, caseErrs, ownErrs, ownQs,
            counts, ownOf, flatOwnCodes, routeCredits, testLog2Ratios, biasFactor, ownStateWeights,
            brokenPartIndices, brokenPartShares, postFitsMult);

    public static double[] CaseEvalBlendDoubtedFits(
        int ccHandle,
        double[] fits,
        double allSound,
        double[] aloneBrokens,
        double[] contentPs,
        int[] rIndices,
        double[] flatAlts,
        double total) =>
        CaseEvalKernel.BlendDoubtedFits(
            ccHandle, fits, allSound, aloneBrokens, contentPs, rIndices, flatAlts, total);

    public static double[] CaseEvalCombineFits(
        int nc,
        int[] which,
        double[] t,
        byte[] declarations,
        double defaultErr,
        double[] rsWeights,
        double[] mcWeights,
        double[] cfWeights,
        double[] wAll,
        double[] weights) =>
        CaseEvalKernel.CombineFits(
            nc, which, t, declarations, defaultErr, rsWeights, mcWeights, cfWeights, wAll, weights);

    public static int[] CaseEvalGoodClassesForBit(int ccRepsHandle, long[] fallbackWorlds, int bit) =>
        CaseEvalKernel.GoodClassesForBit(ccRepsHandle, fallbackWorlds, bit);

    public static double[] CaseEvalMergeGoodLiarFits(
        int ccRepsHandle,
        long[] fallbackWorlds,
        double[] fits,
        double[] lied,
        int bit,
        double bluffWeight,
        double odds) =>
        CaseEvalKernel.MergeGoodLiarFits(ccRepsHandle, fallbackWorlds, fits, lied, bit, bluffWeight, odds);
}

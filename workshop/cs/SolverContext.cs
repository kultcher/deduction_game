using System;
using System.Collections.Generic;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace Demonologist.Workshop;

/// <summary>
/// Compact 8-byte representation of a candidate alignment/modifier world.
/// Bit layout inside Raw (58 bits used, bits 58..63 always 0):
///   bits  0..17 (18 bits): Evil bitmask (supports up to 18 people)
///   bits 18..35 (18 bits): Holders bitmask (supports up to 18 people)
///   bits 36..41 ( 6 bits): Marked + 2 (-1 = none, 0..17 = index)
///   bits 42..45 ( 4 bits): ModifierCode + 2 (-2 = absent/default "marked", -1 = custom,
///                          0 = "delusional", 1 = "marked", 2 = "ill_omened", 3 = "unrequited" (the Lovers and Sleepwalker 1.0 before the burdens prototype); 4 was the Muddler, removed Nov 20)
///   bits 46..51 ( 6 bits): DemonRaw + 2 (-2 = key absent, -1 = explicit -1, 0..17 = index)
///   bits 52..57 ( 6 bits): ConvertedRaw + 2 (-2 = key absent, -1 = explicit -1, 0..17 = index)
/// </summary>
[StructLayout(LayoutKind.Sequential, Pack = 1)]
public readonly struct WorldEntry : IEquatable<WorldEntry>
{
    public const int ModAbsentDefaultMarked = -2;
    public const int ModUnknownExplicit = -1;
    public const int ModDelusional = 0;
    public const int ModMarked = 1;
    // 2 and 3 were the Lovers and Sleepwalker 1.0 (retired, burdens prototype).
    public const int ModIllOmened = 2;
    public const int ModUnrequited = 3;

    public readonly long Raw;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public WorldEntry(long raw)
    {
        Raw = raw;
    }

    public int Evil
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get => (int)(Raw & 0x3FFFFL);
    }

    public int Holders
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get => (int)((Raw >> 18) & 0x3FFFFL);
    }

    public int Marked
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get => (int)((Raw >> 36) & 0x3FL) - 2;
    }

    public int ModifierCode
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get => (int)((Raw >> 42) & 0xFL) - 2;
    }

    public int EffectiveModifier
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get
        {
            int code = ModifierCode;
            return code == ModAbsentDefaultMarked ? ModMarked : code;
        }
    }

    public int SecretModIndex
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get
        {
            int code = ModifierCode;
            return code < 0 ? -1 : code;
        }
    }

    public int DemonRaw
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get => (int)((Raw >> 46) & 0x3FL) - 2;
    }

    public bool HasDemon
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get => DemonRaw != -2;
    }

    public int DemonOrMinusOne
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get
        {
            int d = DemonRaw;
            return d < 0 ? -1 : d;
        }
    }

    public int ConvertedRaw
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get => (int)((Raw >> 52) & 0x3FL) - 2;
    }

    public bool HasConverted
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get => ConvertedRaw != -2;
    }

    public int ConvertedOrMinusOne
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get
        {
            int c = ConvertedRaw;
            return c < 0 ? -1 : c;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static WorldEntry Pack(int evil, int holders, int marked, int modCode, int demonRaw, int convertedRaw)
    {
        long raw = ((long)(evil & 0x3FFFF))
                 | ((long)(holders & 0x3FFFF) << 18)
                 | ((long)((marked + 2) & 0x3F) << 36)
                 | ((long)((modCode + 2) & 0xF) << 42)
                 | ((long)((demonRaw + 2) & 0x3F) << 46)
                 | ((long)((convertedRaw + 2) & 0x3F) << 52);
        return new WorldEntry(raw);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public WorldEntry WithDemon(int demonIdx) =>
        Pack(Evil, Holders, Marked, ModifierCode, demonIdx, ConvertedRaw);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public WorldEntry WithConverted(int convertedIdx) =>
        Pack(Evil, Holders, Marked, ModifierCode, DemonRaw, convertedIdx);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static int ParseModifierCode(string modifier) => modifier switch
    {
        "delusional" => ModDelusional,
        "marked" => ModMarked,
        "ill_omened" => ModIllOmened,
        "unrequited" => ModUnrequited,
        _ => ModUnknownExplicit
    };

    public bool Equals(WorldEntry other) => Raw == other.Raw;
    public override bool Equals(object? obj) => obj is WorldEntry other && Raw == other.Raw;
    public override int GetHashCode() => Raw.GetHashCode();
}

/// <summary>
/// Central C# solver arena and memoization context. Cleared atomically from
/// workshop/caches.gd :: WorkshopCaches.clear_all() -> SolverBridge.ClearContext().
/// </summary>
internal static class SolverContext
{
    // GDScript parses 1e-30 one ULP below IEEE nearest (0x39B4484BFEEBC29F vs ...C2A0).
    internal static readonly double GdFloor1e30 = BitConverter.Int64BitsToDouble(0x39B4484BFEEBC29FL);

    internal sealed class UniverseMeta
    {
        public long[]? EvilBits;
        public long[]? DeludedBits;
        public bool PlainBits;
        public bool HasWorldBits;

        public int[]? SigRep;
        public int[]? SigOf;
        public bool SigIsLive;
        public int SigNPeople;
        public bool HasSigGroups;

        public int[]? PlainTeams;
        public int[]? PlainTeamOf;
        public bool HasPlainTeams;

        public int[]? CurseTeams;
        public int[]? CurseTeamOf;
        public bool HasCurseTeams;
    }

    private static readonly Dictionary<string, long[]> UniverseStride3Cache = new(16);
    private static readonly List<long[]> PackedUniverses = new(64);
    private static readonly Dictionary<string, int> PackedUniverseByKey = new(64);
    private static readonly Dictionary<int, UniverseMeta> UniverseMetaByHandle = new(64);
    private static readonly List<LiveActivityKernel.CompiledMovementFactor> MovementFactors = new(64);
    private static readonly List<CaseEvalKernel.CompiledCaseEntry> CompiledCases = new(64);
    internal sealed class RoleConstraintMemoEntry
    {
        public readonly Dictionary<long, double> Weights = new(256);
        public int[] ForbiddenSpecs = Array.Empty<int>();
        public bool Live;
        public bool ViewIsEmpty;
        public bool HasCurse;
        public int CurseFrom;
        public int CurseUntil;
        public bool Populated;
    }

    private static readonly List<RoleConstraintMemoEntry> RoleConstraintMemos = new(256);

    internal readonly struct ProfileCacheKey : IEquatable<ProfileCacheKey>
    {
        public readonly bool IncludeConverted;
        public readonly int[] Homes;
        public readonly int[] Deaths;
        public readonly int[] DemonEvents;
        public readonly bool HasCurse;
        public readonly int CurseFrom;
        public readonly int CurseUntil;
        public readonly int[] CardInts;
        public readonly double[] CardDoubles;
        private readonly int _hash;

        public ProfileCacheKey(
            bool includeConverted,
            int[] homes,
            int[] deaths,
            int[] demonEvents,
            bool hasCurse,
            int curseFrom,
            int curseUntil,
            int[] cardInts,
            double[] cardDoubles)
        {
            IncludeConverted = includeConverted;
            Homes = homes;
            Deaths = deaths;
            DemonEvents = demonEvents;
            HasCurse = hasCurse;
            CurseFrom = curseFrom;
            CurseUntil = curseUntil;
            CardInts = cardInts;
            CardDoubles = cardDoubles;
            int h = 17;
            unchecked
            {
                h = h * 31 + (includeConverted ? 1 : 0);
                h = h * 31 + (hasCurse ? 1 : 0);
                h = h * 31 + curseFrom;
                h = h * 31 + curseUntil;
                h = h * 31 + homes.Length;
                for (int i = 0; i < homes.Length; i++) h = h * 31 + homes[i];
                h = h * 31 + deaths.Length;
                for (int i = 0; i < deaths.Length; i++) h = h * 31 + deaths[i];
                h = h * 31 + demonEvents.Length;
                for (int i = 0; i < demonEvents.Length; i++) h = h * 31 + demonEvents[i];
                h = h * 31 + cardInts.Length;
                for (int i = 0; i < cardInts.Length; i++) h = h * 31 + cardInts[i];
                h = h * 31 + cardDoubles.Length;
                for (int i = 0; i < cardDoubles.Length; i++)
                {
                    long bits = BitConverter.DoubleToInt64Bits(cardDoubles[i]);
                    h = h * 31 + (int)(bits ^ (bits >> 32));
                }
            }
            _hash = h;
        }

        public bool Equals(ProfileCacheKey other)
        {
            if (_hash != other._hash
                || IncludeConverted != other.IncludeConverted
                || HasCurse != other.HasCurse
                || CurseFrom != other.CurseFrom
                || CurseUntil != other.CurseUntil
                || Homes.Length != other.Homes.Length
                || Deaths.Length != other.Deaths.Length
                || DemonEvents.Length != other.DemonEvents.Length
                || CardInts.Length != other.CardInts.Length
                || CardDoubles.Length != other.CardDoubles.Length)
                return false;
            if (!Homes.AsSpan().SequenceEqual(other.Homes)) return false;
            if (!Deaths.AsSpan().SequenceEqual(other.Deaths)) return false;
            if (!DemonEvents.AsSpan().SequenceEqual(other.DemonEvents)) return false;
            if (!CardInts.AsSpan().SequenceEqual(other.CardInts)) return false;
            for (int i = 0; i < CardDoubles.Length; i++)
            {
                if (BitConverter.DoubleToInt64Bits(CardDoubles[i]) != BitConverter.DoubleToInt64Bits(other.CardDoubles[i]))
                    return false;
            }
            return true;
        }

        public override bool Equals(object? obj) => obj is ProfileCacheKey other && Equals(other);
        public override int GetHashCode() => _hash;
    }

    private const int LiveProfilesCacheCap = 4096;
    private static readonly Dictionary<ProfileCacheKey, double[]> LiveProfilesCache = new(512);

    public static bool TryGetLiveProfiles(in ProfileCacheKey key, out double[] result) =>
        LiveProfilesCache.TryGetValue(key, out result!);

    public static void StoreLiveProfiles(in ProfileCacheKey key, double[] result)
    {
        if (LiveProfilesCache.Count >= LiveProfilesCacheCap)
        {
            LiveProfilesCache.Clear();
        }
        // Snapshot input arrays so callers mutating pooled arrays can never corrupt keys.
        var owned = new ProfileCacheKey(
            key.IncludeConverted,
            (int[])key.Homes.Clone(),
            (int[])key.Deaths.Clone(),
            (int[])key.DemonEvents.Clone(),
            key.HasCurse,
            key.CurseFrom,
            key.CurseUntil,
            (int[])key.CardInts.Clone(),
            (double[])key.CardDoubles.Clone());
        LiveProfilesCache[owned] = result;
    }

    internal readonly struct NightSliceVal
    {
        public readonly double H0;
        public readonly double H1;
        public readonly double H2;
        public readonly double H3;
        public readonly double H4;

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public NightSliceVal(double h0, double h1, double h2, double h3, double h4)
        {
            H0 = h0;
            H1 = h1;
            H2 = h2;
            H3 = h3;
            H4 = h4;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public double Get(int haunt) => haunt switch
        {
            0 => H0,
            1 => H1,
            2 => H2,
            3 => H3,
            _ => H4,
        };
    }

    internal readonly struct PersonSliceKey : IEquatable<PersonSliceKey>
    {
        public readonly long Lo;
        public readonly long Hi;

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public PersonSliceKey(
            int alignCode,
            int currentAlign,
            int effProfKind,
            int roleCode,
            int giftRepDest,
            int sexBit,
            int medMask,
            long extraRateBits)
        {
            Lo = ((long)(alignCode & 0x3))
               | ((long)(currentAlign & 0x3) << 2)
               | ((long)(effProfKind & 0xF) << 4)
               | ((long)(roleCode & 0xF) << 8)
               | ((long)((giftRepDest + 1) & 0xF) << 12)
               | ((long)(sexBit & 0x1) << 16)
               | ((long)(uint)medMask << 17);
            Hi = extraRateBits;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public bool Equals(PersonSliceKey other) => Lo == other.Lo && Hi == other.Hi;
        public override bool Equals(object? obj) => obj is PersonSliceKey other && Equals(other);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public override int GetHashCode()
        {
            unchecked
            {
                ulong h = ((ulong)Lo * 0x9E3779B97F4A7C15UL) ^ ((ulong)Hi * 0xBF58476D1CE4E5B9UL);
                return (int)(h ^ (h >> 32));
            }
        }
    }

    internal readonly struct NightEnvKey : IEquatable<NightEnvKey>
    {
        public readonly int Night;
        public readonly int[] Homes;
        public readonly int[] Deaths;
        public readonly int[] DemonSlice;
        public readonly int[] NightCardInts;
        public readonly int IntLen;
        public readonly double[] NightCardDoubles;
        public readonly int DblLen;
        private readonly int _hash;

        public NightEnvKey(
            int night,
            int[] homes,
            int homesHash,
            int[] deaths,
            int deathsHash,
            int[] demonSlice,
            int demonHash,
            int[] nightCardInts,
            int intLen,
            double[] nightCardDoubles,
            int dblLen,
            int nightCardsHash)
        {
            Night = night;
            Homes = homes;
            Deaths = deaths;
            DemonSlice = demonSlice;
            NightCardInts = nightCardInts;
            IntLen = intLen;
            NightCardDoubles = nightCardDoubles;
            DblLen = dblLen;
            unchecked
            {
                int h = 17;
                h = h * 31 + night;
                h = h * 31 + homesHash;
                h = h * 31 + deathsHash;
                h = h * 31 + demonHash;
                h = h * 31 + nightCardsHash;
                _hash = h;
            }
        }

        public NightEnvKey CloneOwned()
        {
            int[] dSlice = new int[5];
            Array.Copy(DemonSlice, 0, dSlice, 0, 5);
            int[] cInts = IntLen > 0 ? new int[IntLen] : Array.Empty<int>();
            if (IntLen > 0) Array.Copy(NightCardInts, 0, cInts, 0, IntLen);
            double[] cDbls = DblLen > 0 ? new double[DblLen] : Array.Empty<double>();
            if (DblLen > 0) Array.Copy(NightCardDoubles, 0, cDbls, 0, DblLen);
            return new NightEnvKey(
                Night,
                (int[])Homes.Clone(),
                0,
                (int[])Deaths.Clone(),
                0,
                dSlice,
                0,
                cInts,
                IntLen,
                cDbls,
                DblLen,
                0,
                _hash);
        }

        private NightEnvKey(
            int night,
            int[] homes,
            int _h1,
            int[] deaths,
            int _h2,
            int[] demonSlice,
            int _h3,
            int[] nightCardInts,
            int intLen,
            double[] nightCardDoubles,
            int dblLen,
            int _h4,
            int hash)
        {
            Night = night;
            Homes = homes;
            Deaths = deaths;
            DemonSlice = demonSlice;
            NightCardInts = nightCardInts;
            IntLen = intLen;
            NightCardDoubles = nightCardDoubles;
            DblLen = dblLen;
            _hash = hash;
        }

        public bool Equals(NightEnvKey other)
        {
            if (_hash != other._hash
                || Night != other.Night
                || Homes.Length != other.Homes.Length
                || Deaths.Length != other.Deaths.Length
                || IntLen != other.IntLen
                || DblLen != other.DblLen)
                return false;
            if (!Homes.AsSpan().SequenceEqual(other.Homes)) return false;
            if (!Deaths.AsSpan().SequenceEqual(other.Deaths)) return false;
            if (!DemonSlice.AsSpan(0, 5).SequenceEqual(other.DemonSlice.AsSpan(0, 5))) return false;
            if (IntLen > 0 && !NightCardInts.AsSpan(0, IntLen).SequenceEqual(other.NightCardInts.AsSpan(0, IntLen))) return false;
            for (int i = 0; i < DblLen; i++)
            {
                if (BitConverter.DoubleToInt64Bits(NightCardDoubles[i]) != BitConverter.DoubleToInt64Bits(other.NightCardDoubles[i]))
                    return false;
            }
            return true;
        }

        public override bool Equals(object? obj) => obj is NightEnvKey other && Equals(other);
        public override int GetHashCode() => _hash;
    }

    internal sealed class NightEnvBucket
    {
        public readonly Dictionary<PersonSliceKey, NightSliceVal>[] ByPerson;

        public NightEnvBucket(int nPeople)
        {
            ByPerson = new Dictionary<PersonSliceKey, NightSliceVal>[nPeople];
            for (int p = 0; p < nPeople; p++)
            {
                ByPerson[p] = new Dictionary<PersonSliceKey, NightSliceVal>(8);
            }
        }
    }

    private const int NightEnvCacheCap = 8192;
    private static readonly Dictionary<NightEnvKey, NightEnvBucket> NightEnvCache = new(512);
    public static bool NightSliceCacheEnabled = true;
    private static long _nightSliceHits;
    private static long _nightSliceMisses;
    private static long _nightEnvHits;
    private static long _nightEnvMisses;

    public static NightEnvBucket GetOrCreateNightEnvBucket(in NightEnvKey lookupKey, int nPeople)
    {
        if (NightEnvCache.TryGetValue(lookupKey, out NightEnvBucket? existing))
        {
            _nightEnvHits++;
            return existing;
        }
        _nightEnvMisses++;
        if (NightEnvCache.Count >= NightEnvCacheCap)
        {
            NightEnvCache.Clear();
        }
        var bucket = new NightEnvBucket(nPeople);
        NightEnvCache[lookupKey.CloneOwned()] = bucket;
        return bucket;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static void AddNightSliceStats(long hits, long misses)
    {
        _nightSliceHits += hits;
        _nightSliceMisses += misses;
    }

    public static long[] GetNightSliceCacheStats() =>
        new long[] { NightEnvCache.Count, _nightSliceHits, _nightSliceMisses, _nightEnvHits, _nightEnvMisses };

    public static void Clear()
    {
        UniverseStride3Cache.Clear();
        PackedUniverses.Clear();
        PackedUniverses.TrimExcess();
        PackedUniverseByKey.Clear();
        UniverseMetaByHandle.Clear();
        MovementFactors.Clear();
        MovementFactors.TrimExcess();
        PresenceWeights.Clear();
        PresenceWeights.TrimExcess();
        CompiledCases.Clear();
        CompiledCases.TrimExcess();
        RoleConstraintMemos.Clear();
        RoleConstraintMemos.TrimExcess();
        LiveProfilesCache.Clear();
        NightEnvCache.Clear();
        _nightSliceHits = 0;
        _nightSliceMisses = 0;
        _nightEnvHits = 0;
        _nightEnvMisses = 0;
        LiveActivityKernel.ClearNightPrepScratch();
    }

    public static int CachedUniverseCount => UniverseStride3Cache.Count;
    public static int RegisteredHandleCount => PackedUniverses.Count;
    public static int RegisteredMovementFactorCount => MovementFactors.Count;
    public static int RegisteredCompiledCaseCount => CompiledCases.Count;

    public static bool TryGetUniverse(string cacheKey, out long[] stride3) =>
        UniverseStride3Cache.TryGetValue(cacheKey, out stride3!);

    public static void StoreUniverse(string cacheKey, long[] stride3)
    {
        if (UniverseStride3Cache.Count >= 16)
        {
            UniverseStride3Cache.Clear();
        }
        UniverseStride3Cache[cacheKey] = stride3;
    }

    public static int LookupPackedUniverseHandle(string key) =>
        PackedUniverseByKey.TryGetValue(key, out int handle) ? handle : -1;

    public static int RegisterPackedUniverse(string key, long[] packedWorlds)
    {
        if (!string.IsNullOrEmpty(key) && PackedUniverseByKey.TryGetValue(key, out int existing))
        {
            return existing;
        }
        int handle = PackedUniverses.Count;
        PackedUniverses.Add(packedWorlds);
        if (!string.IsNullOrEmpty(key))
        {
            PackedUniverseByKey[key] = handle;
        }
        return handle;
    }

    public static int RegisterIndexedSubUniverse(string subKey, int baseHandle, int[] indices)
    {
        if (!string.IsNullOrEmpty(subKey) && PackedUniverseByKey.TryGetValue(subKey, out int existing))
        {
            return existing;
        }
        if (baseHandle < 0 || baseHandle >= PackedUniverses.Count)
        {
            return -1;
        }
        long[] baseWorlds = PackedUniverses[baseHandle];
        long[] sliced = new long[indices.Length];
        for (int i = 0; i < indices.Length; i++)
        {
            sliced[i] = baseWorlds[indices[i]];
        }
        int handle = PackedUniverses.Count;
        PackedUniverses.Add(sliced);
        if (!string.IsNullOrEmpty(subKey))
        {
            PackedUniverseByKey[subKey] = handle;
        }
        return handle;
    }

    public static long[] ResolveWorlds(int handle, int[] subsetIndices, long[] fallbackWorlds)
    {
        if (handle < 0 || handle >= PackedUniverses.Count)
        {
            return fallbackWorlds;
        }
        long[] baseWorlds = PackedUniverses[handle];
        if (subsetIndices.Length == 0)
        {
            return baseWorlds;
        }
        long[] sub = new long[subsetIndices.Length];
        for (int i = 0; i < subsetIndices.Length; i++)
        {
            sub[i] = baseWorlds[subsetIndices[i]];
        }
        return sub;
    }

    public static UniverseMeta GetOrCreateUniverseMeta(int handle)
    {
        if (handle < 0 || handle >= PackedUniverses.Count)
        {
            return new UniverseMeta();
        }
        if (!UniverseMetaByHandle.TryGetValue(handle, out UniverseMeta? meta))
        {
            meta = new UniverseMeta();
            UniverseMetaByHandle[handle] = meta;
        }
        return meta;
    }

    public static int GetUniverseSize(int handle) =>
        (handle >= 0 && handle < PackedUniverses.Count) ? PackedUniverses[handle].Length : 0;

    public static void ClearRoleConstraintMemos() => RoleConstraintMemos.Clear();

    public static int CreateRoleConstraintMemo()
    {
        int slot = RoleConstraintMemos.Count;
        RoleConstraintMemos.Add(new RoleConstraintMemoEntry());
        return slot;
    }

    public static RoleConstraintMemoEntry? GetRoleConstraintMemo(int slot) =>
        (slot >= 0 && slot < RoleConstraintMemos.Count) ? RoleConstraintMemos[slot] : null;

    private static readonly List<double[]> PresenceWeights = new(16);

    /// <summary>A registered array of doubles for a CaseEval movement factor (the Augur's crossing blob).</summary>
    public static int RegisterPresenceWeights(double[] weights)
    {
        int handle = PresenceWeights.Count;
        PresenceWeights.Add((double[])weights.Clone());
        return handle;
    }

    public static double[] GetPresenceWeights(int handle) =>
        (handle >= 0 && handle < PresenceWeights.Count) ? PresenceWeights[handle] : Array.Empty<double>();

    public static int RegisterMovementFactor(LiveActivityKernel.CompiledMovementFactor factor)
    {
        int handle = MovementFactors.Count;
        MovementFactors.Add(factor);
        return handle;
    }

    public static LiveActivityKernel.CompiledMovementFactor? GetMovementFactor(int handle) =>
        (handle >= 0 && handle < MovementFactors.Count) ? MovementFactors[handle] : null;

    public static int RegisterCompiledCase(CaseEvalKernel.CompiledCaseEntry entry)
    {
        int handle = CompiledCases.Count;
        CompiledCases.Add(entry);
        return handle;
    }

    public static CaseEvalKernel.CompiledCaseEntry? GetCompiledCase(int handle) =>
        (handle >= 0 && handle < CompiledCases.Count) ? CompiledCases[handle] : null;

    public static void ClearCompiledCases()
    {
        CompiledCases.Clear();
        CompiledCases.TrimExcess();
        PresenceWeights.Clear();
        PresenceWeights.TrimExcess();
    }

    public static void ClearMovementFactors()
    {
        MovementFactors.Clear();
        MovementFactors.TrimExcess();
        // CompiledCases hold MovementFactors indices inside MoveFactorSpecs; keep them consistent.
        ClearCompiledCases();
    }
}

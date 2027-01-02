using System;
using System.Collections.Generic;
using System.Numerics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace Demonologist.Workshop;

/// <summary>
/// Slice C2 1:1 port of workshop/live_activity.gd.
/// Covers:
///   - Night route bitmask enumeration, Lamplighter counts (routes / _paths)
///   - Persistent night-walk / habitual evening block likelihoods (_likelihood / _profile_paths / _observed)
///   - Scene crossing probabilities (crossing_probability)
///   - Three-valued structured trace evaluation (evaluate_trace_for_person: locations, quarter, connection)
///   - Joint movement & two-trace passer likelihood contractions + Scion succession splits (score)
/// Preserves exact IEEE-754 double summation and multiplication order (--tol 0).
/// </summary>
internal static class LiveActivityKernel
{
    // GDScript parses the literal 1e-30 one ULP low (0x39B4484BFEEBC29F; IEEE nearest is
    // ...C2A0). GDScript is the oracle, so the floor uses Godot's bits, not C#'s 1e-30.
    // 1e-12 and 1e-20 parse identically in both and need no such constant.
    private static readonly double GdFloor1e30 = BitConverter.Int64BitsToDouble(0x39B4484BFEEBC29FL);

    // Canonical block order matching C.BLOCKS = {"square", "market", "docks", "hill"}:
    public const int BlockSquare = 0;
    public const int BlockMarket = 1;
    public const int BlockDocks = 2;
    public const int BlockHill = 3;
    public const int BlockCount = 4;

    // LiveCard packed int stride (20 int32s per card; 2 doubles per card in cardDoubles):
    public const int CardStride = 20;

    // Card kind codes (slot 0):
    public const int KindOther = 0;
    public const int KindSighting = 1;
    public const int KindTrace = 3;
    public const int KindCoverage = 4;

    // Tuning values from sim/tuning.gd, injected at bridge init via SolverBridge.ConfigureTuning().
    // Initialized to NaN so any unconfigured access fails loudly in debug and release builds.
    private static double _vigilMiss = double.NaN;
    private static double _walkerClaimGift = double.NaN;
    private static double _walkerClaimHome = double.NaN;
    private static double _stayHomeWalk = double.NaN;
    private static double _monitorBrokenWalkedChance = double.NaN;
    private static double _ownFaceExcuseMax = double.NaN;

    private static double RequireTuning(double value, string name)
    {
        if (double.IsNaN(value))
            throw new InvalidOperationException(
                $"LiveActivityKernel.{name} was read before SolverBridge.ConfigureTuning() initialized it from sim/tuning.gd.");
        return value;
    }

    public static double VigilMiss => RequireTuning(_vigilMiss, nameof(VigilMiss));
    public static double WalkerClaimGift => RequireTuning(_walkerClaimGift, nameof(WalkerClaimGift));
    public static double WalkerClaimHome => RequireTuning(_walkerClaimHome, nameof(WalkerClaimHome));
    public static double StayHomeWalk => RequireTuning(_stayHomeWalk, nameof(StayHomeWalk));
    public static double MonitorBrokenWalkedChance => RequireTuning(_monitorBrokenWalkedChance, nameof(MonitorBrokenWalkedChance));
    public static double OwnFaceExcuseMax => RequireTuning(_ownFaceExcuseMax, nameof(OwnFaceExcuseMax));

    public static bool IsTuningConfigured =>
        !double.IsNaN(_vigilMiss) && !double.IsNaN(_walkerClaimGift)
        && !double.IsNaN(_walkerClaimHome) && !double.IsNaN(_stayHomeWalk)
        && !double.IsNaN(_monitorBrokenWalkedChance) && !double.IsNaN(_ownFaceExcuseMax);

    public static void ConfigureTuning(double vigilMiss, double walkerClaimGift, double walkerClaimHome, double stayHomeWalk, double monitorBrokenWalkedChance, double ownFaceExcuseMax)
    {
        if (double.IsNaN(vigilMiss) || double.IsInfinity(vigilMiss))
            throw new ArgumentOutOfRangeException(nameof(vigilMiss), "VigilMiss must be finite.");
        if (double.IsNaN(walkerClaimGift) || double.IsInfinity(walkerClaimGift))
            throw new ArgumentOutOfRangeException(nameof(walkerClaimGift), "WalkerClaimGift must be finite.");
        if (double.IsNaN(walkerClaimHome) || double.IsInfinity(walkerClaimHome))
            throw new ArgumentOutOfRangeException(nameof(walkerClaimHome), "WalkerClaimHome must be finite.");
        if (double.IsNaN(stayHomeWalk) || double.IsInfinity(stayHomeWalk))
            throw new ArgumentOutOfRangeException(nameof(stayHomeWalk), "StayHomeWalk must be finite.");
        if (double.IsNaN(monitorBrokenWalkedChance) || double.IsInfinity(monitorBrokenWalkedChance))
            throw new ArgumentOutOfRangeException(nameof(monitorBrokenWalkedChance), "MonitorBrokenWalkedChance must be finite.");
        if (double.IsNaN(ownFaceExcuseMax) || double.IsInfinity(ownFaceExcuseMax))
            throw new ArgumentOutOfRangeException(nameof(ownFaceExcuseMax), "OwnFaceExcuseMax must be finite.");
        _vigilMiss = vigilMiss;
        _walkerClaimGift = walkerClaimGift;
        _walkerClaimHome = walkerClaimHome;
        _stayHomeWalk = stayHomeWalk;
        _monitorBrokenWalkedChance = monitorBrokenWalkedChance;
        _ownFaceExcuseMax = ownFaceExcuseMax;
    }

    internal static void ClearTuningForTest()
    {
        _vigilMiss = double.NaN;
        _walkerClaimGift = double.NaN;
        _walkerClaimHome = double.NaN;
        _stayHomeWalk = double.NaN;
        _monitorBrokenWalkedChance = double.NaN;
        _ownFaceExcuseMax = double.NaN;
    }
    public const int KindAlibi = 5;
    // 6 was KindDropped (drops removed, Nov 19).
    public const int KindReport = 7;
    public const int KindClaim = 8;
    public const int KindSecretClaim = 9;
    /// <summary>The Confessor's summons, one per person after the real cards (night -1):
    /// [3] person, [10] workplace block, [11]/[12] known haunt blocks (-1: unknown haunt, -2: no haunt in slot);
    /// doubles: the chance a Confessor is dealt, the workplace chance. The path builder only.</summary>
    public const int KindSummon = 10;
    /// <summary>A refusal to say where one was on a night (REFUSAL_ANSWER_WEIGHT, Michael, Nov 30):
    /// [3] the refuser; doubles: the answer weight (the power on its likelihood), the good
    /// out-rate. At home it shows nothing; out, it reads like the refuser's own "home".</summary>
    public const int KindRefusal = 11;
    /// <summary>An unquoted/quoted "I saw my own face" claim, packed when compact == false for
    /// RecomputeFaceFields (own_faces/share_told/face_told/says_there; Michael, Dec 27).
    /// doubles[c*2] always holds hearing_weight (never 1 - self_doubt).</summary>
    public const int KindOwnFace = 12;

    // Card flag bits (slot 1):
    public const int FlagQuoted = 1 << 0;
    public const int FlagTestimonyOnly = 1 << 1;
    public const int FlagHasRelaySource = 1 << 2;
    public const int FlagHasHearingWeight = 1 << 3;
    public const int FlagComplete = 1 << 4;
    public const int FlagHasGuardClaim = 1 << 5;
    public const int FlagDutyOnly = 1 << 6;
    // 1 << 7 was FlagItemDrop (drops removed, Nov 19).
    public const int FlagTraceHasFamily = 1 << 8;
    public const int FlagRoleIsNightWalk = 1 << 9;
    /// The listener's own knowledge of a night it spent at home (WorkshopBridge, the listener's
    /// view): out has likelihood 1 - cardDoubles[c * 2] (packed as 1 - its self-doubt).
    public const int FlagKnownSelf = 1 << 10;
    /// A person's own "I was out" (LiveAssessment.activity_card): only their word, so it binds
    /// only where they're good, and it's no hard route constraint.
    public const int FlagAdmitted = 1 << 11;
    /// A sighting that places its teller (LiveActivity.teller_place; Michael, Nov 20): where the
    /// teller is good, a street sighting puts them out on that block that night, and one from
    /// their window (FlagTellerAtHome: their own block) at home or out on their own block.
    /// Heard at cardDoubles[c * 2]: a path that doesn't fit has likelihood 1 - that.
    public const int FlagTellerAt = 1 << 12;
    public const int FlagTellerAtHome = 1 << 13;
    /// The sighting was told while the Revenant's curse could have converted its teller (its
    /// statement time inside the curse window): in a world where the teller is the converted
    /// person, it is an evil teller's word, whatever night it is about (Codex on #474).
    public const int FlagTellerToldCursed = 1 << 14;
    /// A burden claim that explains its claimant's night walks (burdens prototype: Unrequited).
    public const int FlagClaimWalks = 1 << 15;
    /// The listener's own night out (live_activity_profiles.gd own_home_cards): the blocks it
    /// walked, as a mask in slot 17 (reading-note gap 2).
    public const int FlagKnownRoute = 1 << 16;
    /// A glimpse a Changeling's stolen face could explain (live_activity_pack.gd); slot 2 of its
    /// doubles is the chance that person's face was the one worn that night. One face a night
    /// explains every glimpse of it that night, so it applies once per path: each contradicting
    /// glimpse's "says nothing" share (1 - hearing weight) is combined in _faceProd, and the path
    /// is weighed fc + (1 - fc) * _faceProd once at the end (FaceClose), whatever the card order
    /// (Codex on #780).
    public const int FlagMayBeFace = 1 << 17;
    /// The Demon couldn't be seen out that night (the Vindictus, dark_nights.gd; Michael, Dec 29): in its own profile it shows to a
    /// glimpse, a watch or the player's lookout as somebody at home would.
    public const int FlagDemonHidden = 1 << 18;
    [System.ThreadStatic] private static double _faceProd;
    [System.ThreadStatic] private static double _faceChance;
    private static void FaceReset() { _faceProd = 1.0; _faceChance = -1.0; }
    /// A glimpse's face chance, or a Night Watch list's error, for one person. Those proven innocent
    /// keep the whole chance of being the stolen face, which is less for everyone else on a night
    /// they were glimpsed (live_activity_pack.gd; Codex on #911): who in the mask in slot 18, and
    /// their own figure, in billionths, in slot 19.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double ChanceFor(int cardIdx, int off, int personBit, int[] cardInts, double[] cardDoubles) =>
        (cardInts[off + 18] & personBit) != 0 ? cardInts[off + 19] * 1e-9 : cardDoubles[cardIdx * 2 + 1];
    // Someone a vigil should have seen leave and didn't: missed at VigilMiss, as far as the listener
    // credits the player's word, as it does what the vigil did see (Michael, Dec 21: "X did not leave
    // their home" and "nobody stirred" rest on the player's word alike).
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double VigilAbsence(int cardIdx, double[] cardDoubles) =>
        1.0 - cardDoubles[cardIdx * 2] * (1.0 - VigilMiss);
    // How often a good person out still says "home" (live_activity_pack.gd _own_home_out_rate). A
    // holder of the Unrequited has a visit to hide whatever gift they claim (Michael, Dec 21), so
    // their own worlds read the older rate, in slot 19 in billionths.
    [System.ThreadStatic] private static bool _unrequitedWorld;
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double OwnHomeOutRate(int cardIdx, int off, int[] cardInts, double[] cardDoubles) =>
        _unrequitedWorld ? cardInts[off + 19] * 1e-9 : cardDoubles[cardIdx * 2 + 1];
    private static double FaceClose() => _faceChance < 0.0 ? 1.0 : _faceChance + (1.0 - _faceChance) * _faceProd;

    // Movement role codes (slot 7):
    public const int MoveRoleEmpty = 0;
    public const int MoveRoleNightwatch = 1;
    /// A Night Watch's reading is packed as a watch that speaks of one person only (the mask in slot 16;
    /// 0 for a list, which speaks of everyone): of the rest it says nothing (Michael, Dec 24).
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool WatchSilentOn(int off, int personBit, int[] cardInts) =>
        cardInts[off + 16] != 0 && (cardInts[off + 16] & personBit) == 0;
    public const int MoveRoleWarden = 2;
    public const int MoveRoleLamplighter = 3;
    public const int MoveRoleVeteran = 4;
    public const int MoveRoleMedium = 5;
    public const int MoveRoleOther = 6;
    public const int MoveRoleMonitor = 7;
    /// The Sexton: it walks every block on the night it tolls (Michael, Nov 21), told by its
    /// own toll report, whose night is in slot 17.
    public const int MoveRoleSexton = 8;
    /// <summary>The Confessor rework: [11] the meeting place's block, [16] the named good.</summary>
    public const int MoveRoleConfessor = 9;

    // Profile kind codes:
    private const int ProfOrdinary = 0;
    private const int ProfGift = 1;
    private const int ProfMinion = 3;
    private const int ProfDemon = 4;

    // Alignment codes:
    public const int AlignGood = 0;
    public const int AlignMinion = 1;
    public const int AlignDemon = 2;
    public const int AlignConverted = 3;

    /// <summary>
    /// Compact representation of a night path on the 4-block pairwise-connected map.
    /// StayHome: BlockMask = 0, FirstBlock = LastBlock = -1, IsLampTour = false.
    /// Direct / Detour: BlockMask != 0, FirstBlock = home, LastBlock = destination (0..3), IsLampTour = false.
    /// LampTour (C.BLOCKS.keys()): BlockMask = 0xF, FirstBlock = the walker's home (where they
    /// leave their house; the tour itself runs in block order), LastBlock = 3 ("hill"), IsLampTour = true.
    /// </summary>
    internal readonly struct PathSpec
    {
        public readonly int BlockMask;
        public readonly int FirstBlock;
        public readonly int LastBlock;
        public readonly bool IsLampTour;
        public readonly double Weight;
        /// <summary>A Confessor's summons: the walker believes it stayed home (its own word
        /// on the night, and the listener's own memory, stay sincere).</summary>
        public readonly bool Summoned;
        /// <summary>The blocks of the walker's own errand, which is all it remembers: BlockMask
        /// without a summons on the way.</summary>
        public readonly int OwnMask;
        /// <summary>A minion out in someone else's face (the Changeling; Michael, Dec 12, option (a);
        /// Codex on #963): a glimpse that may be a stolen face can't see it as itself, but a Vigil, a
        /// trace or a toll-night sighting still can.</summary>
        public readonly bool Disguised;

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public PathSpec(int blockMask, int firstBlock, int lastBlock, bool isLampTour, double weight = 1.0, bool summoned = false, int ownMask = -1, bool disguised = false)
        {
            BlockMask = blockMask;
            FirstBlock = firstBlock;
            LastBlock = lastBlock;
            IsLampTour = isLampTour;
            Weight = weight;
            Summoned = summoned;
            OwnMask = ownMask >= 0 ? ownMask : blockMask;
            Disguised = disguised;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public PathSpec WithWeight(double weight) => new(BlockMask, FirstBlock, LastBlock, IsLampTour, weight, Summoned, OwnMask, Disguised);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public PathSpec AsDisguised(double weight) => new(BlockMask, FirstBlock, LastBlock, IsLampTour, weight, Summoned, OwnMask, true);

        /// <summary>This walk with the Confessor's summons on `block` first: home, the meeting
        /// place, then its own errand. It remembers only the errand.</summary>
        public PathSpec Via(int block, double weight = 1.0) =>
            new(BlockMask | (1 << block), FirstBlock, LastBlock, IsLampTour, weight, false, OwnMask, Disguised);

        public bool Out
        {
            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            get => LastBlock >= 0;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public bool HasBlock(int blockCode) =>
            blockCode >= 0 && blockCode < BlockCount && (BlockMask & (1 << blockCode)) != 0;

        /// <summary>
        /// Matches C.vigil_sees_path(block, path, home): a vigil sees only people leaving home
        /// on its block (Nov 17), the Lamplighter's and Sexton's tours included (Nov 19).
        /// FirstBlock is the walker's home for every path that leaves it.
        /// </summary>
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public bool VigilSees(int blockCode) =>
            LastBlock >= 0 && blockCode >= 0 && FirstBlock == blockCode;

        public static PathSpec StayHome(double weight = 1.0) => new(0, -1, -1, false, weight);

        public static PathSpec LampTour(int home, double weight = 1.0) => new(0xF, home, BlockHill, true, weight);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static PathSpec Route(int home, int dest, double weight = 1.0) =>
            new((1 << home) | (1 << dest), home, dest, false, weight);
    }

    internal sealed class SceneTableData
    {
        public int VictimIdx;
        public int SceneTraceCount;
        public bool TwoCited;
        public double[] W1 = Array.Empty<double>();
        public double[] W2 = Array.Empty<double>();
        public double[] CrossGood = Array.Empty<double>();
        public double[] CrossMinion = Array.Empty<double>();
        public double[] CrossConverted = Array.Empty<double>();
    }

    internal sealed class ScionSplitData
    {
        public int ExecutedIdx;
        public int AliveDemonMask;
        public int ExecDay = int.MaxValue;
        /// <summary>The quiet-night guards for each side of the succession (AttachGuards), or null.</summary>
        public GuardSet? PreGuards;
        public GuardSet? PostGuards;
        public double[] PreGood = Array.Empty<double>();
        public double[] PreMinion = Array.Empty<double>();
        public double[] PreDemon = Array.Empty<double>();
        public double[] PostGood = Array.Empty<double>();
        public double[] PostMinion = Array.Empty<double>();
        public double[] PostDemon = Array.Empty<double>();
        public SceneTableData[] PreScenes = Array.Empty<SceneTableData>();
        public SceneTableData[] PostScenes = Array.Empty<SceneTableData>();
        /// <summary>The divisors for PreGood and PostGood in BaseScore, or null for those (a
        /// Night Watch list's broken branch takes its sound branch's; SetListNorm).</summary>
        public double[]? NormPreGood;
        public double[]? NormPostGood;
    }

    internal sealed class CompiledMovementFactor
    {
        public int PeopleCount;
        public bool HasConvertedProfiles;
        public double TracePasserEps;
        public double TraceUnknownWeight;
        public double[] ProfGood = Array.Empty<double>();
        public double[] ProfMinion = Array.Empty<double>();
        public double[] ProfDemon = Array.Empty<double>();
        public double[] ProfConverted = Array.Empty<double>();
        /// <summary>A good person's profile in worlds where they hold Unrequited (burdens
        /// prototype; ComputeUnrequitedProfiles). Empty when the script doesn't deal it.</summary>
        public double[] ProfUnrequited = Array.Empty<double>();
        public SceneTableData[] SceneTables = Array.Empty<SceneTableData>();
        public ScionSplitData[] ScionSplits = Array.Empty<ScionSplitData>();
        /// <summary>Share of the script's possible demons that never walk at night (0 = walking only).
        /// Above 0, every profile is the walking one and ScoreWorldCore mixes whole-world scores:
        /// (1-s)*walk + s*day*HexFactor, a day demon moving like a minion.</summary>
        public double DayDemonShare;
        /// <summary>The Hexer's kills (docs/demon_types_plan.md, step 3): for each demon kill or
        /// attack, the victim's regular places with each person's chance of having hexed them
        /// that day. Empty unless DayDemonShare &gt; 0. See HexFactor.</summary>
        public HexKill[] HexKills = Array.Empty<HexKill>();
        public double HexFloor;
        /// <summary>Executions that could be a Scion succession: in such a world the kills
        /// before ExecDay are scored against the executed demon (see ScoreDayType).</summary>
        public HexSuccession[] HexSuccessions = Array.Empty<HexSuccession>();
        /// <summary>Sightings that could be invented (AttachContests): per person, null or the
        /// sighters whose word about them is weighed by their alignment in each world.</summary>
        public SightingContest?[] Contests = Array.Empty<SightingContest?>();
        public double ContestTruth;
        /// <summary>Warden guards on quiet nights (AttachGuards), or null.</summary>
        public GuardSet? Guards;
        /// <summary>A Night Watch list that is sound or broken as a whole (AttachListMix;
        /// BACKLOG "A Night Watch list that wrongly names the listener", Michael, Nov 18).
        /// -1 for none. Otherwise, in a world where the watcher is good, the list is sound with
        /// chance 1 - ListMixBroken (scored as ListMixNext, every name at its small error) or
        /// broken (ListMixAlt, the same evidence without the list: it says nothing about who
        /// walked). In a world where the watcher is evil, ListMixNext, whose sighting contest
        /// already lets an evil teller say anything. The factor's own profiles go unused.</summary>
        public int ListMixWatcher = -1;
        public double ListMixBroken;
        public CompiledMovementFactor? ListMixNext;
        public CompiledMovementFactor? ListMixAlt;
        /// <summary>The chance a broken list says these words, as often as an honest one would,
        /// from what an outsider could know (the contests' balance), computed in
        /// LiveActivity._list_mix. The branches already score on one scale (NormGood).</summary>
        public double ListMixAltScale = 1.0;
        /// <summary>The divisor for ProfGood in BaseScore, or null for ProfGood. A broken branch
        /// (and every factor under it) divides by its sound branch's good profiles, so the two
        /// branches score on one scale in every component (Codex on #273).</summary>
        public double[]? NormGood;
        /// <summary>The list was told while the curse could have converted its watcher
        /// (LiveActivity._told_cursed): in a world where the watcher is the converted person, it
        /// takes the evil-teller path, as the sighting contest does (Codex on #273).</summary>
        public bool ListMixToldCursed;
        /// <summary>A Lamplighter's count mixed the same way (Michael, Nov 19, the Lamplighter fix
        /// (b), step 1): unlike a list, a count has no sighting contest, so in a world where its
        /// teller is evil (or the converted person, told while cursed) it takes the broken branch
        /// outright: an evil Lamplighter can give any number. False for a Night Watch list, whose
        /// path is unchanged.</summary>
        public bool ListMixEvilTakesAlt;
        /// <summary>The sound branch is impossible: the count fits no route mask of the other
        /// movement evidence (LiveActivity._list_mix). It scores 0, so a good teller's world keeps
        /// only the broken branch, weighed by its chance, and the count tells against the
        /// teller by fit, as a contradicted list does. False for a Night Watch list.</summary>
        public bool ListMixSoundZero;
        /// <summary>The hanged Ill-Omened claimants whose omen window covers this list or count
        /// (card.omen_claimants, LiveAssessment.omen_windows). In a world where one of them truly
        /// holds Ill-Omened, every good reader's gift was poisoned that night, so a good teller's
        /// list or count takes the broken branch outright (Codex on #547). 0 for none.</summary>
        public int ListMixOmenMask;
        /// <summary>A night after a hanging that may have been one nobody could be seen on (the Vindictus;
        /// Michael, Dec 24; LiveActivity._dark_mix), or null. The factor's own profiles go unused.</summary>
        public DarkMixData? Dark;
        /// <summary>Who passed the list or count on, where it was heard only second-hand (LiveActivity.packed_passers;
        /// Michael, Dec 23): in a world where they're all evil it's their invention, and takes the evil teller's
        /// path. 0 for one heard from its reader.</summary>
        public int ListMixPassers;
        /// <summary>A script with a Maniac on it: which Minion, if any, does the killing (AttachManiac), or null.</summary>
        public ManiacData? Maniac;
        /// <summary>Monitor `walked == true` role-crossing tables attached via AttachMonitorTables.</summary>
        public MonitorTableData[] MonitorTables = Array.Empty<MonitorTableData>();
    }

    /// <summary>A Minion who hunts in the Demon's place until they're hanged, the Demon at home meanwhile
    /// (docs/design/maniac_judge.md; Michael, Dec 24). One hidden fact for the whole case: no Maniac was dealt, or one
    /// of the world's Minions is it, each as likely as any Minion on the script (1 / Kinds). ManiacScore.</summary>
    internal sealed class ManiacData
    {
        public int Kinds;
        /// <summary>The chance a passer leaves a trace at a scene (Tuning.Setup.EXTRA_TRACE_CHANCE).</summary>
        public double ExtraTrace;
        /// <summary>The first night each person could no longer hunt: their hanging, or never.</summary>
        public int[] Ends = Array.Empty<int>();
        /// <summary>Precomputed hunt-night bitmasks indexed by [bell + 1][m].</summary>
        public int[][] HuntMasks = Array.Empty<int[]>();
        /// <summary>Killed at night: the Maniac never kills itself, so not the Maniac.</summary>
        public int Barred;
        /// <summary>Each told toll of the Sexton's bell: a night the Maniac kept home and the Demon hunted, where its teller is good.</summary>
        public ManiacBell[] Bells = Array.Empty<ManiacBell>();
        /// <summary>The same evidence with the hunter home on some nights, as the "demon" column: for the Demon by
        /// [bell + 1][the Maniac], and for the Maniac by [bell + 1]. Null means no night at home, this factor itself.</summary>
        public CompiledMovementFactor?[][] DemonHome = Array.Empty<CompiledMovementFactor?[]>();
        public CompiledMovementFactor?[] Hunter = Array.Empty<CompiledMovementFactor?>();
        public int[] SceneNights = Array.Empty<int>();
        /// <summary>A third cited trace's weights, by scene, or empty.</summary>
        public double[][] W3 = Array.Empty<double[]>();
        public ManiacReading[] Readings = Array.Empty<ManiacReading>();
        /// <summary>Beside a Breathstealer, the nights the Maniac and the Demon are each known to have hunted, as bits
        /// (Maniac.hunted), and how far a killing that doesn't fit is still allowed for. 0 with another Demon.</summary>
        public int ManiacHunted, DemonHunted;
        public double Misfit = 1.0;
    }

    /// <summary>A Sexton's toll, with who told it and who passed it on.</summary>
    internal struct ManiacBell
    {
        public int Night;
        public ManiacTeller By;
        /// <summary>The chance the gift was poisoned that night: it rang, and stopped nobody.</summary>
        public double Broken;
    }

    /// <summary>Who told a reading, the Medium who relayed it from the dead (-1: nobody), who passed it on, and the hanged
    /// Ill-Omened claimants whose window covers it.</summary>
    internal struct ManiacTeller
    {
        public int Source, Relay, Passers, OmenMask;
        public bool ToldCursed;
    }

    /// <summary>A reading that says something of who the Maniac is, given what RoleConstraints already made of it: a
    /// Veteran's (who could have come from there) or a Gravedigger's (whether the hanged Minion was the Maniac).</summary>
    internal struct ManiacReading
    {
        public bool IsRole;
        public ManiacTeller By;
        public int Night, Mask, CanHunt;
        public bool NamesManiac;
        /// <summary>A Coroner's list of who came for someone killed that night: the Maniac if NamesManiac, else the Demon.</summary>
        public bool Killer;
        public double Broken;
    }

    /// <summary>One night weighed as an ordinary one (Next) and as one the Demon couldn't be seen on (Alt), by whether the hanged soul was a
    /// Minion; or, with TypeShare, the whole town with another Demon (Next) and with the Vindictus (Alt).</summary>
    internal sealed class DarkMixData
    {
        public CompiledMovementFactor? Next;
        public CompiledMovementFactor? Alt;
        public int[] Hanged = Array.Empty<int>();
        /// <summary>Who could have risen as a Scion had the hanged soul been the Demon; 0 where none could.</summary>
        public int Heirs;
        /// <summary>The chance the Demon is the Vindictus, when this mixes the two; 0 for one night's node.</summary>
        public double TypeShare;
        public double MarkedChance;
    }

    /// <summary>Compiled per-card data for a Monitor "a R walked on B" report (walked == true).
    /// Scores P(the randomly picked crosser matches R | world) / q, where q = 0.6 / scriptRoles
    /// is the broken/lying Monitor baseline for naming a specific role.</summary>
    internal sealed class MonitorTableData
    {
        /// <summary>Who passed the report on, where it was heard only second-hand (LiveActivity.packed_passers).</summary>
        public int Passers;
        public int SourceIdx;
        /// <summary>The role it names is the Maniac's (ManiacScore).</summary>
        public bool NamesManiac;
        public int Night;
        public int RoleKind;            // 0 good, 1 minion, 2 demon, -1 off-script
        public int TargetGoodIdx;       // 0..TownCount-1 if RoleKind == 0, else -1
        public int MonitorGoodIdx;      // index of "monitor" in script town roles, or -1
        public int TownCount;
        public int MinionCount;
        public int DemonCount;
        public int DeclaredDemonCount;
        public int OmenMask;
        public bool ToldCursed;
        public bool NightCursed;
        public bool DemonRoleMatchesActual;
        public bool Nobody;              // "no one walked by my house" (A8): scored by pNobody
        public double BrokenChance;
        public double HearingWeight;
        public double MarkedEvilChance;
        public int[] ClaimedGoodIdx = Array.Empty<int>();
        public double[] CrossGood = Array.Empty<double>();
        public double[] CrossMinion = Array.Empty<double>();
        public double[] CrossDemon = Array.Empty<double>();
        public double[] CrossConverted = Array.Empty<double>();
    }

    /// <summary>A Warden's guard of a door on a night the Demon killed nobody. In a world where
    /// the Warden and the guarded person are both good, the guard held with chance R: the
    /// Demon's walk that night ended at that door. The Demon's profile mixes over which of
    /// those guards held: AltDemon[T - 1] is its profile with an attack at the door of each
    /// guard in the non-empty subset T.</summary>
    internal sealed class GuardSet
    {
        public int[] Sources = Array.Empty<int>();
        public int[] Targets = Array.Empty<int>();
        public int[] Nights = Array.Empty<int>();
        public double[] R = Array.Empty<double>();
        /// <summary>The curse window: a converted person is evil only on nights inside it.</summary>
        public bool HasCurse;
        public int CurseFrom;
        public int CurseUntil;
        public double[][] AltDemon = Array.Empty<double[]>();
    }

    /// <summary>A person's evidence with some sighters' sightings of them removed. In a world
    /// where any of those sighters is evil, their sightings may be invented: the person's
    /// profile is Truth * the usual profile + (1 - Truth) * C * the profile without them.
    /// C is the honest sightings' prior-weighted mean likelihood ratio, so an invented
    /// sighting is as likely as an honest one on average and the priors decide.</summary>
    internal sealed class SightingContest
    {
        public int[] Sighters = Array.Empty<int>();
        /// <summary>Per non-empty subset m of Sighters (index m - 1): good, minion, demon, converted.</summary>
        public double[][] Alt = Array.Empty<double[]>();
        public double[] C = Array.Empty<double>();
        /// <summary>Per sighter j: null, or (when j told some of these sightings while
        /// converted by the curse) per subset m containing j, indexed m - 1, the profile with
        /// the other sighters' sightings removed and only j's cursed ones. Used in a world
        /// where j is the converted person and not originally evil.</summary>
        public double[][][] ConvAlt = Array.Empty<double[][]>();
        public double[][] ConvC = Array.Empty<double[]>();
        /// <summary>With quiet-night guards (AttachGuards): per subset m (index m - 1), the
        /// demon profile without those sightings for each guard subset T (index T - 1); and
        /// the same per converted sighter j. Null without guards.</summary>
        public double[][]? GuardAlt;
        public double[][][]? ConvGuardAlt;
    }

    internal sealed class HexSuccession
    {
        public int ExecutedIdx;
        public int ExecDay;
        public int AliveDemonMask;
    }

    internal sealed class HexKill
    {
        public int AliveMask;        // living at that night
        public int Night;            // the night of the kill
        public int[] RegMasks = Array.Empty<int>();       // per place: its regulars (known work and haunts)
        public double[][] Shares = Array.Empty<double[]>(); // per place: P(person i hexed it that day)
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool IsRelevantCard(int kind, int moveRoleCode) =>
        kind == KindSighting
        || kind == KindTrace
        || kind == KindCoverage
        || kind == KindAlibi
        || kind == KindRefusal
        || (kind == KindReport && ((moveRoleCode >= MoveRoleNightwatch && moveRoleCode <= MoveRoleMedium) || moveRoleCode == MoveRoleMonitor || moveRoleCode == MoveRoleConfessor));

    /// <summary>
    /// 1:1 port of LiveActivity.role_of(cards, person, knowledge).
    /// Returns (moveRoleCode, roleToken, isNightWalk).
    /// </summary>
    private static (int MoveRoleCode, int RoleToken, bool IsNightWalk) RoleOf(
        int personIdx,
        int selfIdx,
        int ownMoveRoleCode,
        int ownRoleToken,
        bool ownRoleNightWalk,
        int[] cardInts,
        int cardCount)
    {
        if (selfIdx >= 0 && personIdx == selfIdx)
        {
            return (ownMoveRoleCode, ownRoleToken, ownRoleNightWalk);
        }
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int flags = cardInts[off + 1];
            if ((flags & FlagHasRelaySource) != 0 && (flags & FlagQuoted) == 0 && cardInts[off + 12] == personIdx)
            {
                // "medium": MoveRoleMedium, fixed token 5, night_walk = true
                return (MoveRoleMedium, -5, true);
            }
            int kind = cardInts[off];
            if ((flags & FlagQuoted) == 0 && (flags & FlagTestimonyOnly) == 0
                && cardInts[off + 2] == personIdx
                && (kind == KindClaim || kind == KindReport))
            {
                return (cardInts[off + 7], cardInts[off + 8], (flags & FlagRoleIsNightWalk) != 0);
            }
        }
        return (MoveRoleEmpty, 0, false);
    }

    /// <summary>
    /// Whether any heard card of this person's says how far it's believed: their own, or one a Medium passes on from the dead.
    /// </summary>
    private static bool AnyHearing(int personIdx, int[] cardInts, int cardCount)
    {
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int flags = cardInts[off + 1];
            if ((flags & FlagHasHearingWeight) != 0
                && (cardInts[off + 2] == personIdx || ((flags & FlagHasRelaySource) != 0 && (flags & FlagQuoted) == 0 && cardInts[off + 12] == personIdx)))
            {
                return true;
            }
        }
        return false;
    }

    private static double RoleHearing(
        int personIdx,
        int roleToken,
        int moveRoleCode,
        int[] cardInts,
        double[] cardDoubles,
        int cardCount)
    {
        double strength = 0.0;
        double passedOn = 0.0;
        bool claimed = false;
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int flags = cardInts[off + 1];
            int kind = cardInts[off];
            if (moveRoleCode == MoveRoleMedium && (flags & FlagHasRelaySource) != 0 && (flags & FlagQuoted) == 0 && cardInts[off + 12] == personIdx)
            {
                passedOn = Math.Max(passedOn, cardDoubles[c * 2]);
            }
            if ((flags & FlagQuoted) == 0 && (flags & FlagTestimonyOnly) == 0
                && cardInts[off + 2] == personIdx
                && (kind == KindClaim || kind == KindReport))
            {
                bool sameRole = roleToken == -5
                    ? cardInts[off + 7] == MoveRoleMedium
                    : (cardInts[off + 8] == roleToken && moveRoleCode != MoveRoleEmpty);
                if (sameRole)
                {
                    claimed = true;
                    double hw = cardDoubles[c * 2];
                    if (hw > strength)
                    {
                        strength = hw;
                    }
                }
            }
        }
        // Passing on the dead's word declares the Medium too, as far as it was believed (playtest 54238): but only to someone who hasn't heard them
        // claim it. Told "I'm the Medium" and half believing it, they don't come to believe it by being told more (seed 100004).
        return claimed ? strength : passedOn;
    }

    // --- 1. LiveActivity.routes(...) ---

    /// <summary>
    /// Evaluates LiveActivity.routes(...) across all movement nights.
    /// headerInts:
    ///   [0] peopleCount
    ///   [1] strictReports (0/1)
    ///   [2] selfPersonIdx (-1 if none)
    ///   [3] ownMoveRoleCode
    ///   [4] ownRoleToken
    ///   [5] ownRoleNightWalk (0/1)
    /// ownOutingsInts: pairs [night0, outBool0 (0/1), night1, outBool1, ...]
    /// Returns int[] packed output:
    ///   [0] okay (0/1)
    ///   [1] forcedLampCount (L)
    ///   [2 .. 2+L-1] forcedLamp person indices (in exact discovery order)
    ///   [2+L] nightsCount (M)
    ///   followed by M triples: [nightInt, compatibleCount, forcedOutMask]
    /// </summary>
    public static int[] EvaluateRoutes(
        int[] headerInts,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] ownOutingsInts,
        int[] cardInts,
        double[] cardDoubles)
    {
        int n = headerInts[0];
        bool strictReports = headerInts[1] != 0;
        int selfIdx = headerInts[2];
        int ownMoveRoleCode = headerInts[3];
        int ownRoleToken = headerInts[4];
        bool ownRoleNightWalk = headerInts[5] != 0;
        int cardCount = cardInts.Length / CardStride;

        // Collect nights in exact insertion order (lines 111-117)
        var nightsOrder = new List<int>(8);
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int kind = cardInts[off];
            int roleCode = cardInts[off + 7];
            if (!IsRelevantCard(kind, roleCode))
            {
                continue;
            }
            int night = cardInts[off + 9];
            if (night >= 0 && kind != KindTrace && !nightsOrder.Contains(night))
            {
                nightsOrder.Add(night);
            }
        }
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int flags = cardInts[off + 1];
            if ((flags & FlagHasRelaySource) != 0 && (flags & FlagQuoted) == 0)
            {
                int rNight = cardInts[off + 13];
                if (!nightsOrder.Contains(rNight))
                {
                    nightsOrder.Add(rNight);
                }
            }
        }

        bool okay = true;
        var forcedLamp = new List<int>(4);
        int mCount = nightsOrder.Count;
        int[] nightResults = new int[mCount * 3];

        // Precompute role_of(cards, person, knowledge) once per person
        int[] personMoveRole = new int[n];
        for (int i = 0; i < n; i++)
        {
            personMoveRole[i] = RoleOf(i, selfIdx, ownMoveRoleCode, ownRoleToken, ownRoleNightWalk, cardInts, cardCount).MoveRoleCode;
        }

        Span<PathSpec> candBuf = stackalloc PathSpec[6 + BlockCount * BlockCount];
        Span<double> summonAt = stackalloc double[BlockCount];
        var personOptions = new List<PathSpec>[n];
        for (int i = 0; i < n; i++)
        {
            personOptions[i] = new List<PathSpec>(6);
        }

        for (int ni = 0; ni < mCount; ni++)
        {
            int night = nightsOrder[ni];
            int forced = 0;
            int possible = 0;

            for (int i = 0; i < n; i++)
            {
                var opts = personOptions[i];
                opts.Clear();

                if (night >= personDeathBeforeNight[i])
                {
                    opts.Add(PathSpec.StayHome());
                }
                else
                {
                    int home = personHomes[i];
                    int roleCode = personMoveRole[i];
                    int candCount = 5;
                    candBuf[0] = PathSpec.StayHome();
                    candBuf[1] = PathSpec.Route(home, BlockSquare);
                    candBuf[2] = PathSpec.Route(home, BlockMarket);
                    candBuf[3] = PathSpec.Route(home, BlockDocks);
                    candBuf[4] = PathSpec.Route(home, BlockHill);
                    if (roleCode == MoveRoleEmpty || roleCode == MoveRoleLamplighter
                        || (roleCode == MoveRoleSexton && SextonTolled(i, night, cardInts, cardCount)))
                    {
                        candBuf[5] = PathSpec.LampTour(home);
                        candCount = 6;
                    }
                    // A walk of its own with the Confessor's summons first can reach a third block
                    // (World._summon), so two sightings there needn't conflict, nor make it the
                    // Lamplighter. The Confessor itself is never called. An errand on the walker's
                    // own block counts too (home, the summons, home: a Warden guarding a neighbour).
                    if (roleCode != MoveRoleConfessor
                        && SummonChance(i, night, home, personDeathBeforeNight, cardInts, cardDoubles, cardCount, summonAt) > 0.0)
                    {
                        for (int d = 0; d < BlockCount; d++)
                        {
                            for (int b = 0; b < BlockCount; b++)
                            {
                                if (b != home && b != d && summonAt[b] > 0.0)
                                {
                                    candBuf[candCount++] = candBuf[1 + d].Via(b);
                                }
                            }
                        }
                    }

                    int ownOutConstraint = -1; // -1 = none, 0 = false, 1 = true
                    if (i == selfIdx)
                    {
                        for (int oi = 0; oi + 1 < ownOutingsInts.Length; oi += 2)
                        {
                            if (ownOutingsInts[oi] == night)
                            {
                                ownOutConstraint = ownOutingsInts[oi + 1];
                                break;
                            }
                        }
                    }

                    for (int pIdx = 0; pIdx < candCount; pIdx++)
                    {
                        PathSpec path = candBuf[pIdx];
                        bool isOut = path.Out;
                        if (ownOutConstraint >= 0 && isOut != (ownOutConstraint != 0))
                        {
                            continue;
                        }

                        bool pathOk = true;
                        for (int c = 0; c < cardCount; c++)
                        {
                            int off = c * CardStride;
                            int flags = cardInts[off + 1];
                            bool quoted = (flags & FlagQuoted) != 0;

                            if (strictReports && (flags & FlagHasRelaySource) != 0 && !quoted
                                && cardInts[off + 12] == i && cardInts[off + 13] == night)
                            {
                                int hearth = cardInts[off + 14];
                                pathOk = pathOk && isOut && hearth >= 0 && path.LastBlock == hearth;
                            }

                            if (cardInts[off + 9] != night || quoted)
                            {
                                if (!pathOk) break;
                                continue;
                            }

                            int kind = cardInts[off];
                            if (kind == KindSighting && (cardDoubles[c * 2] < 1.0 || (flags & (FlagAdmitted | FlagMayBeFace)) != 0))
                            {
                                if (!pathOk) break;
                                continue;
                            }

                            if (kind == KindSighting && (cardInts[off + 4] & (1 << i)) != 0)
                            {
                                int blk = cardInts[off + 10];
                                bool complete = (flags & FlagComplete) != 0;
                                bool blkOk = (blk == -1) || (complete ? path.VigilSees(blk) : path.HasBlock(blk));
                                pathOk = pathOk && isOut && blkOk;
                                if ((flags & FlagHasGuardClaim) != 0)
                                {
                                    pathOk = pathOk && isOut && blk >= 0 && path.LastBlock == blk;
                                }
                            }
                            else if (kind == KindSighting && (flags & FlagComplete) != 0 && (cardInts[off + 5] & (1 << i)) == 0)
                            {
                                // Logical consistency (both cards true): the vigil rules the route out. The
                                // probabilistic score is softer (VigilMiss): the town allows a missed sighting.
                                pathOk = pathOk && !path.VigilSees(cardInts[off + 10]);
                            }
                            else if (kind == KindAlibi && cardInts[off + 3] == i && (cardInts[off + 1] & FlagKnownSelf) == 0)
                            {
                                // (The listener's own home night is soft: a Sleepwalker may walk.)
                                pathOk = pathOk && !isOut;
                            }
                            else if (kind == KindCoverage && cardDoubles[c * 2] >= 1.0 && (cardInts[off + 5] & (1 << i)) == 0)
                            {
                                pathOk = pathOk && !path.VigilSees(cardInts[off + 10]);
                            }
                            else if (kind == KindReport && cardInts[off + 7] == MoveRoleNightwatch)
                            {
                                int watchBlk = cardInts[off + 11];
                                if (strictReports && cardInts[off + 2] == i)
                                {
                                    pathOk = pathOk && isOut && watchBlk >= 0 && path.LastBlock == watchBlk;
                                }
                                else if (strictReports && (flags & FlagDutyOnly) == 0 && !WatchSilentOn(off, 1 << i, cardInts))
                                {
                                    bool inPath = path.HasBlock(watchBlk);
                                    bool inSeen = (cardInts[off + 6] & (1 << i)) != 0;
                                    pathOk = pathOk && (inPath == inSeen);
                                }
                            }
                            else if (strictReports && kind == KindReport && cardInts[off + 7] == MoveRoleMonitor
                                && cardInts[off + 2] != i && (flags & FlagDutyOnly) == 0 && cardInts[off + 17] == 0)
                            {
                                // "No one walked by my house": nobody else's route crossed the Monitor's block.
                                pathOk = pathOk && !path.HasBlock(cardInts[off + 11]);
                            }
                            else if (strictReports && kind == KindReport && cardInts[off + 7] == MoveRoleWarden && cardInts[off + 2] == i)
                            {
                                int wBlk = cardInts[off + 10];
                                pathOk = pathOk && isOut && wBlk >= 0 && path.LastBlock == wBlk;
                            }
                            else if (strictReports && kind == KindReport && cardInts[off + 7] == MoveRoleMedium && cardInts[off + 2] == i)
                            {
                                int mBlk = cardInts[off + 11];
                                pathOk = pathOk && isOut && mBlk >= 0 && path.LastBlock == mBlk;
                            }
                            else if (strictReports && kind == KindReport && cardInts[off + 7] == MoveRoleLamplighter && cardInts[off + 2] == i)
                            {
                                pathOk = pathOk && path.IsLampTour;
                            }

                            if (!pathOk)
                            {
                                break;
                            }
                        }

                        if (pathOk)
                        {
                            opts.Add(path);
                        }
                    }
                }

                if (opts.Count == 0)
                {
                    okay = false;
                }
                else
                {
                    bool allOut = true;
                    bool anyOut = false;
                    bool allLamp = true;
                    for (int k = 0; k < opts.Count; k++)
                    {
                        bool o = opts[k].Out;
                        allOut = allOut && o;
                        anyOut = anyOut || o;
                        allLamp = allLamp && opts[k].IsLampTour;
                    }
                    if (allOut) forced |= (1 << i);
                    if (anyOut) possible |= (1 << i);
                    // A Sexton's toll walk covers every block too, but it's no sign of a Lamplighter
                    // (Codex on #562): only a walker the routes force onto the tour is inferred one.
                    if (allLamp && personMoveRole[i] != MoveRoleSexton && !forcedLamp.Contains(i))
                    {
                        forcedLamp.Add(i);
                    }
                }
            }

            // Collect active Lamplighter count cards on this night
            var lampSources = new List<int>(2);
            var lampCounts = new List<int>(2);
            var lampPosMasks = new List<int>(2);
            for (int c = 0; c < cardCount; c++)
            {
                int off = c * CardStride;
                int flags = cardInts[off + 1];
                if (cardInts[off] != KindReport || (flags & FlagDutyOnly) != 0
                    || cardInts[off + 9] != night || (flags & FlagQuoted) != 0
                    || cardInts[off + 7] != MoveRoleLamplighter)
                {
                    continue;
                }
                lampSources.Add(cardInts[off + 2]);
                lampCounts.Add(cardInts[off + 17]);
                lampPosMasks.Add(cardInts[off + 6]);
            }

            int compatibleCount = 0;
            int commonForcedOut = (1 << n) - 1;
            int maskLimit = 1 << n;

            for (int mask = 0; mask < maskLimit; mask++)
            {
                if ((mask & forced) != forced || (mask & ~possible) != 0)
                {
                    continue;
                }
                bool valid = true;
                for (int lc = 0; lc < lampSources.Count; lc++)
                {
                    int src = lampSources[lc];
                    int otherMask = src >= 0 ? (mask & ~(1 << src)) : mask;
                    int posReq = lampPosMasks[lc];
                    if (BitOperations.PopCount((uint)otherMask) != lampCounts[lc]
                        || posReq < 0
                        || (mask & posReq) != posReq)
                    {
                        valid = false;
                        break;
                    }
                }
                if (valid)
                {
                    compatibleCount++;
                    commonForcedOut &= mask;
                }
            }

            if (compatibleCount == 0)
            {
                okay = false;
                commonForcedOut = 0;
            }

            nightResults[ni * 3] = night;
            nightResults[ni * 3 + 1] = compatibleCount;
            nightResults[ni * 3 + 2] = commonForcedOut;
        }

        okay = okay && forcedLamp.Count <= 1;

        int outLen = 2 + forcedLamp.Count + 1 + nightResults.Length;
        int[] result = new int[outLen];
        result[0] = okay ? 1 : 0;
        result[1] = forcedLamp.Count;
        for (int i = 0; i < forcedLamp.Count; i++)
        {
            result[2 + i] = forcedLamp[i];
        }
        int baseN = 2 + forcedLamp.Count;
        result[baseN] = mCount;
        Array.Copy(nightResults, 0, result, baseN + 1, nightResults.Length);
        return result;
    }

    // --- 2. LiveActivity._likelihood & crossing_probability ---

    private static void BuildProfileWeights(
        int personIdx,
        int alignCode,
        int[] cardInts,
        double[] cardDoubles,
        int cardCount,
        Span<int> outProfKinds,
        Span<double> outProfWeights,
        out int profCount,
        out int roleCode)
    {
        var roleInfo = RoleOf(personIdx, -1, MoveRoleEmpty, 0, false, cardInts, cardCount);
        roleCode = roleInfo.MoveRoleCode;
        int roleToken = roleInfo.RoleToken;
        bool gift = roleInfo.IsNightWalk;

        if (alignCode != AlignGood && alignCode != AlignConverted)
        {
            outProfKinds[0] = alignCode == AlignDemon ? ProfDemon : ProfMinion;
            outProfWeights[0] = 1.0;
            profCount = 1;
            return;
        }

        bool hasSourceHw = roleCode != MoveRoleEmpty && AnyHearing(personIdx, cardInts, cardCount);

        // A good person is home or out on a walking gift, nothing else: the generic "night secret"
        // (a good soul out on an errand of their own) is gone, its share kept home (Michael, Dec 21:
        // night secrets abandoned for strictly mechanical solutions). Only a burden that walks
        // (Unrequited) explains a good walk now, in its own worlds and through a claim of it.
        if (roleCode != MoveRoleEmpty && hasSourceHw)
        {
            double strength = RoleHearing(personIdx, roleToken, roleCode, cardInts, cardDoubles, cardCount);
            outProfKinds[0] = ProfOrdinary;
            outProfWeights[0] = SolverBridge.GodotLerpf(0.85, gift ? WalkerClaimHome : 1.0, strength);
            outProfKinds[1] = ProfGift;
            outProfWeights[1] = SolverBridge.GodotLerpf(0.15, gift ? WalkerClaimGift : 0.0, strength);
            profCount = 2;
        }
        else if (roleCode != MoveRoleEmpty && !gift)
        {
            outProfKinds[0] = ProfOrdinary;
            outProfWeights[0] = 1.0;
            profCount = 1;
        }
        else
        {
            outProfKinds[0] = ProfOrdinary;
            outProfWeights[0] = gift ? WalkerClaimHome : 0.85;
            outProfKinds[1] = ProfGift;
            outProfWeights[1] = gift ? WalkerClaimGift : 0.15;
            profCount = 2;
        }
    }

    /// Whether the person's own (unquoted) Sexton report says it tolled on this night.
    private static bool SextonTolled(int personIdx, int night, int[] cardInts, int cardCount)
    {
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            if (cardInts[off] == KindReport && (cardInts[off + 1] & FlagQuoted) == 0
                && cardInts[off + 7] == MoveRoleSexton && cardInts[off + 2] == personIdx
                && cardInts[off + 17] == night)
            {
                return true;
            }
        }
        return false;
    }

    private static List<PathSpec> BuildProfilePaths(
        int personIdx,
        int night,
        int profKind,
        int roleCode,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        int[] cardInts,
        double[] cardDoubles,
        int cardCount,
        bool skipClaimBump = false)
    {
        // The leading pairs (live_activity_pack.gd): (-3, the minion night-walk rate in
        // thousandths), then, with a delayed Demon possible, (-2, its share in thousandths); its
        // visits follow as (-(night + 10), victim).
        double minionRate = 0.25;
        double minionItselfRate = -1.0;
        double delayedShare = 0.0;
        int homeNights = 0;   // (-5, nights as bits): the Demon keeps home then, a Maniac hunting (Maniac.home_events)
        for (int h = 0; h + 1 < demonAttackEvents.Length && demonAttackEvents[h] > -10 && demonAttackEvents[h] < 0; h += 2)
        {
            if (demonAttackEvents[h] == -3) minionRate = demonAttackEvents[h + 1] / 1000.0;
            else if (demonAttackEvents[h] == -4) minionItselfRate = demonAttackEvents[h + 1] / 1000.0;
            else if (demonAttackEvents[h] == -2) delayedShare = demonAttackEvents[h + 1] / 1000.0;
            else if (demonAttackEvents[h] == -5) homeNights = demonAttackEvents[h + 1];
        }
        // The share of a minion's walks in its own face (the rest disguised): 1 without a Changeling.
        double itselfShare = (profKind == ProfMinion && minionItselfRate >= 0.0 && minionRate > 0.0)
            ? Math.Clamp(minionItselfRate / minionRate, 0.0, 1.0) : 1.0;
        bool delayedDemon = delayedShare > 0.0;
        double rate = profKind switch
        {
            ProfDemon => night >= 0 && night < 31 && (homeNights & (1 << night)) != 0 ? 0.0 : (night > 0 ? 1.0 : delayedShare),
            // From the public script (live_activity_pack.gd's leading (-3, thousandths)).
            ProfMinion => minionRate,
            // The Confessor (and the Warden, except against a delayed Demon) has no gift on night 0
            // (min_gift_day = 1), so a night-0 outing isn't their gift.
            ProfGift => night < 1 ? (roleCode == MoveRoleConfessor ? 0.0 : (roleCode == MoveRoleWarden ? delayedShare : 1.0)) : 1.0,
            _ => StayHomeWalk
        };

        if (profKind == ProfOrdinary && !skipClaimBump)
        {
            for (int c = 0; c < cardCount; c++)
            {
                int off = c * CardStride;
                int flags = cardInts[off + 1];
                if (cardInts[off] == KindSecretClaim && (flags & FlagQuoted) == 0
                    && (flags & FlagClaimWalks) != 0
                    && cardInts[off + 3] == personIdx
                    && night >= cardInts[off + 18] && night <= cardInts[off + 19])
                {
                    // A claimed Unrequited holder's visit rate, as far as the claim is believed.
                    double candRate = SolverBridge.GodotLerpf(StayHomeWalk, 0.55, cardDoubles[c * 2]);
                    if (candRate > rate)
                    {
                        rate = candRate;
                    }
                }
            }
        }

        var result = new List<PathSpec>(16);
        if (night >= personDeathBeforeNight[personIdx])
        {
            result.Add(PathSpec.StayHome(1.0));
            return result;
        }
        // A good Sexton walks every block on the night it says it tolled (Michael, Nov 21), so a
        // sighting of it anywhere that night fits; a lying one walks as its evil profile has it.
        if (roleCode == MoveRoleSexton && profKind != ProfDemon && profKind != ProfMinion
            && SextonTolled(personIdx, night, cardInts, cardCount))
        {
            result.Add(PathSpec.LampTour(personHomes[personIdx], 1.0));
            return result;
        }

        int nPeople = personHomes.Length;
        Span<int> destStack = stackalloc int[Math.Max(4, nPeople)];
        int destCount = 0;

        if (profKind == ProfGift && roleCode == MoveRoleMedium)
        {
            // Demon victims' hearths only (not the hanged): a victim of night d is dead from night d + 1.
            for (int p = 0; p < nPeople; p++)
            {
                if (night < personDeathBeforeNight[p])
                {
                    continue;
                }
                bool demonVictim = false;
                for (int e = 0; e + 1 < demonAttackEvents.Length; e += 2)
                {
                    if (demonAttackEvents[e + 1] == p && demonAttackEvents[e] + 1 == personDeathBeforeNight[p])
                    {
                        demonVictim = true;
                        break;
                    }
                }
                if (demonVictim)
                {
                    destStack[destCount++] = personHomes[p];
                }
            }
            if (destCount == 0)
            {
                rate = 0.0;
            }
        }
        else if (profKind == ProfGift && roleCode == MoveRoleWarden)
        {
            for (int p = 0; p < nPeople; p++)
            {
                if (p != personIdx && night < personDeathBeforeNight[p])
                {
                    destStack[destCount++] = personHomes[p];
                }
            }
            if (destCount == 0)
            {
                rate = 0.0;
            }
        }
        else if (profKind == ProfDemon)
        {
            int matchKey = delayedDemon ? -(night + 10) : night;
            bool foundScene = false;
            for (int e = 0; e + 1 < demonAttackEvents.Length; e += 2)
            {
                if (demonAttackEvents[e] == matchKey)
                {
                    foundScene = true;
                    int victimIdx = demonAttackEvents[e + 1];
                    if (victimIdx >= 0 && victimIdx < nPeople)
                    {
                        destStack[destCount++] = personHomes[victimIdx];
                    }
                    break;
                }
            }
            if (!foundScene)
            {
                destStack[0] = BlockSquare;
                destStack[1] = BlockMarket;
                destStack[2] = BlockDocks;
                destStack[3] = BlockHill;
                destCount = 4;
            }
        }
        else
        {
            destStack[0] = BlockSquare;
            destStack[1] = BlockMarket;
            destStack[2] = BlockDocks;
            destStack[3] = BlockHill;
            destCount = 4;
        }

        // Condition an honest walker's gift destination on its own report for this night
        // (weight 1.0 rather than 1/N across all valid blocks), so naming one block doesn't
        // self-convict an honest Warden, Night Watch, Medium, or Confessor while still
        // requiring the reported block to be in the gift's valid destination pool.
        if (profKind == ProfGift && destCount > 0
            && (roleCode == MoveRoleWarden || roleCode == MoveRoleNightwatch || roleCode == MoveRoleMedium || roleCode == MoveRoleConfessor))
        {
            int blkSlot = roleCode == MoveRoleWarden ? 10 : 11;
            int repDest = -1;
            for (int c = 0; c < cardCount; c++)
            {
                int off = c * CardStride;
                if (cardInts[off] == KindReport && (cardInts[off + 1] & FlagQuoted) == 0
                    && cardInts[off + 7] == roleCode && cardInts[off + 2] == personIdx
                    && cardInts[off + 9] == night && cardInts[off + blkSlot] >= 0)
                {
                    repDest = cardInts[off + blkSlot];
                    break;
                }
            }
            if (repDest >= 0)
            {
                for (int di = 0; di < destCount; di++)
                {
                    if (destStack[di] == repDest)
                    {
                        destStack[0] = repDest;
                        destCount = 1;
                        break;
                    }
                }
            }
        }

        result.Add(PathSpec.StayHome(1.0 - rate));
        bool unknownLamp = profKind == ProfGift && roleCode == MoveRoleEmpty;
        int home = personHomes[personIdx];
        if (unknownLamp)
        {
            result.Add(PathSpec.LampTour(home, rate * 0.1));
        }

        double denom = Math.Max(destCount, 1);
        double baseWeight = rate * (unknownLamp ? 0.9 : 1.0) / denom;

        for (int d = 0; d < destCount; d++)
        {
            int dest = destStack[d];
            if (profKind == ProfDemon)
            {
                // demon_routes(home, dest): the direct way only. The Demon never detours.
                result.Add(PathSpec.Route(home, dest, baseWeight));
            }
            else
            {
                PathSpec path = (profKind == ProfGift && roleCode == MoveRoleLamplighter)
                    ? PathSpec.LampTour(home, baseWeight)
                    : PathSpec.Route(home, dest, baseWeight);
                if (itselfShare < 1.0)
                {
                    // Out in its own face, or in another's (Michael, Dec 12, option (a)).
                    result.Add(path.WithWeight(baseWeight * itselfShare));
                    result.Add(path.AsDisguised(baseWeight * (1.0 - itselfShare)));
                }
                else
                {
                    result.Add(path);
                }
            }
        }

        // The real Confessor does the calling, so its gift's own walk is never interrupted.
        if (!(profKind == ProfGift && roleCode == MoveRoleConfessor))
        {
            AddSummons(result, personIdx, night, home, personDeathBeforeNight, cardInts, cardDoubles, cardCount);
        }

        return result;
    }

    /// <summary>
    /// The chance the Confessor summoned this person on this night, with where the summons took
    /// them in `blockWeights` (summing to 1; LiveActivityBase.summon_share / summon_blocks). 0 off
    /// scripts that can deal a Confessor, on night 0, and for the dead.
    /// </summary>
    private static double SummonChance(
        int personIdx,
        int night,
        int home,
        int[] personDeathBeforeNight,
        int[] cardInts,
        double[] cardDoubles,
        int cardCount,
        Span<double> blockWeights)
    {
        blockWeights.Clear();
        if (night < 1 || night >= personDeathBeforeNight[personIdx])
        {
            return 0.0;
        }
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            if (cardInts[off] != KindSummon || cardInts[off + 3] != personIdx)
            {
                continue;
            }
            double share = cardDoubles[c * 2];
            int living = 0;
            for (int p = 0; p < personDeathBeforeNight.Length; p++)
            {
                if (night < personDeathBeforeNight[p])
                {
                    living++;
                }
            }
            // The Confessor's own chance of being in play, once nobody alive that night has claimed
            // it: weighed by how many of the living could still be it (LiveActivityBase.summon_share
            // and mark_confessor_open; Michael, Dec 21). A mask of -1 is a view with no stamp.
            int open = cardInts[off + 16];
            if (open != -1 && share > 0.0)
            {
                int alive = 0;
                for (int p = 0; p < personDeathBeforeNight.Length; p++)
                {
                    if (night < personDeathBeforeNight[p])
                        alive |= 1 << p;
                }
                if ((alive & cardInts[off + 17]) == 0)
                {
                    double fit = share * BitOperations.PopCount((uint)(open & alive)) / Math.Max(1, living);
                    share = fit > 0.0 ? fit / (fit + 1.0 - share) : 0.0;
                }
            }
            double chance = share <= 0.0 ? 0.0 : share / Math.Max(1, living - 2);
            if (chance <= 0.0)
            {
                return 0.0;
            }
            double pWork = cardDoubles[c * 2 + 1];
            int workBlk = cardInts[off + 10];
            int activeHaunts = 0;
            for (int h = 0; h < 2; h++)
            {
                if (cardInts[off + 11 + h] != -2)
                    activeHaunts++;
            }
            if (workBlk < 0)
                pWork = 0.0;
            else if (activeHaunts == 0)
                pWork = 1.0;
            if (pWork > 0.0)
                blockWeights[workBlk] += pWork;
            if (activeHaunts == 0 && workBlk < 0)
            {
                // Neither workplace nor haunts: sim summons at the summoned's own home block.
                blockWeights[home] += 1.0;
            }
            else if (activeHaunts > 0)
            {
                double hw = (1.0 - pWork) / activeHaunts;
                for (int h = 0; h < 2; h++)
                {
                    int hb = cardInts[off + 11 + h];
                    if (hb == -2)
                        continue;
                    if (hb >= 0)
                    {
                        blockWeights[hb] += hw;
                    }
                    else
                    {
                        for (int b = 0; b < BlockCount; b++)
                        {
                            blockWeights[b] += hw / BlockCount;
                        }
                    }
                }
            }
            return chance;
        }
        return 0.0;
    }

    /// <summary>
    /// The Confessor's summons over a night's paths: anyone may be called, the Demon and its
    /// Minions too (Michael, Nov 28: "an evil person summoned still acts that night"; Dec 10). One
    /// with no walk of its own is walked to the meeting place believing it stayed home; one with a
    /// walk goes to the meeting place first, then on (World._summon), so it can be seen on a third
    /// block. Until Dec 10 only good people with nothing else to do could be called here, so a
    /// sighting on a third block all but cleared a summoned Demon.
    /// </summary>
    private static void AddSummons(
        List<PathSpec> paths,
        int personIdx,
        int night,
        int home,
        int[] personDeathBeforeNight,
        int[] cardInts,
        double[] cardDoubles,
        int cardCount)
    {
        Span<double> bw = stackalloc double[BlockCount];
        double chance = SummonChance(personIdx, night, home, personDeathBeforeNight, cardInts, cardDoubles, cardCount, bw);
        if (chance <= 0.0)
        {
            return;
        }
        int own = paths.Count;
        for (int i = 0; i < own; i++)
        {
            PathSpec path = paths[i];
            if (path.Weight <= 0.0)
            {
                continue;
            }
            double called = path.Weight * chance;
            double kept = path.Weight - called;
            for (int b = 0; b < BlockCount; b++)
            {
                if (bw[b] <= 0.0)
                {
                    continue;
                }
                if (!path.Out)
                {
                    paths.Add(new PathSpec((1 << home) | (1 << b), home, b, false, called * bw[b], true));
                }
                else if (path.HasBlock(b))
                {
                    kept += called * bw[b];  // the meeting place is on its way: nothing more to see
                }
                else
                {
                    paths.Add(path.Via(b, called * bw[b]));
                }
            }
            paths[i] = path.WithWeight(kept);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double Observed(
        int cardIdx,
        int[] cardInts,
        double[] cardDoubles,
        int personIdx,
        int eveningBlock,
        PathSpec path,
        int currentAlign,
        int baseAlign)
    {
        int off = cardIdx * CardStride;
        int kind = cardInts[off];
        int flags = cardInts[off + 1];
        bool quoted = (flags & FlagQuoted) != 0;
        if (quoted && kind != KindAlibi)
        {
            return 1.0;
        }
        bool isOut = path.Out;
        int personBit = 1 << personIdx;
        bool hidden = currentAlign == AlignDemon && (flags & FlagDemonHidden) != 0;

        switch (kind)
        {
            case KindSighting:
            {
                if ((flags & FlagTellerAt) != 0 && cardInts[off + 2] == personIdx)
                {
                    if (currentAlign != AlignGood || (baseAlign == AlignConverted && (flags & FlagTellerToldCursed) != 0))
                    {
                        return 1.0;   // an evil teller's word (evil when told) says nothing of where it was
                    }
                    int at = cardInts[off + 10];
                    bool fits = (flags & FlagTellerAtHome) != 0
                        ? (!isOut || path.LastBlock == at || path.IsLampTour)
                        : (isOut && (path.IsLampTour ? path.HasBlock(at) : path.LastBlock == at));
                    return fits ? 1.0 : (1.0 - cardDoubles[cardIdx * 2]);
                }
                if ((cardInts[off + 4] & personBit) != 0)
                {
                    // A glimpse that may be a stolen face can't see a disguised walk as this person
                    // (Michael, Dec 12, option (a); Codex on #963); a Vigil or toll night still can.
                    if (hidden || (path.Disguised && (flags & FlagMayBeFace) != 0))
                    {
                        isOut = false;
                    }
                    int blk = cardInts[off + 10];
                    bool complete = (flags & FlagComplete) != 0;
                    bool matchesBlock = (blk == -1) || (complete ? path.VigilSees(blk) : path.HasBlock(blk));
                    if ((flags & FlagAdmitted) != 0 && currentAlign != AlignGood)
                    {
                        // An evil teller owns the outing but may lie about where (Codex on #372):
                        // a place it truly went, or one picked among the blocks, weighed by how
                        // far the listener credits hearing it.
                        double hw = cardDoubles[cardIdx * 2];
                        double told = !isOut ? 0.0 : (matchesBlock ? 1.0 : 1.0 / BlockCount);
                        return hw * told + (1.0 - hw);
                    }
                    if (!(isOut && matchesBlock) && (flags & FlagMayBeFace) != 0)
                    {
                        _faceProd *= 1.0 - cardDoubles[cardIdx * 2];
                        _faceChance = ChanceFor(cardIdx, off, personBit, cardInts, cardDoubles);
                        return 1.0;
                    }
                    return (isOut && matchesBlock) ? 1.0 : (1.0 - cardDoubles[cardIdx * 2]);
                }
                if ((flags & FlagComplete) != 0 && (cardInts[off + 5] & personBit) == 0)
                {
                    return hidden || !path.VigilSees(cardInts[off + 10]) ? 1.0 : VigilAbsence(cardIdx, cardDoubles);
                }
                return 1.0;
            }
            case KindCoverage:
            {
                if ((cardInts[off + 5] & personBit) == 0)
                {
                    return hidden || !path.VigilSees(cardInts[off + 10]) ? 1.0 : VigilAbsence(cardIdx, cardDoubles);
                }
                return 1.0;
            }
            case KindAlibi:
            {
                if ((flags & FlagKnownSelf) != 0)
                {
                    if (cardInts[off + 3] != personIdx)
                    {
                        return 1.0;
                    }
                    if ((flags & FlagKnownRoute) != 0)
                    {
                        // "I know where I walked": out on exactly those blocks, but for a summons
                        // on the way, which it wouldn't remember.
                        return isOut && path.OwnMask == cardInts[off + 17] ? 1.0 : 1.0 - cardDoubles[cardIdx * 2];
                    }
                    // "I know I was home": only its tiny self-doubt leaves room for being out,
                    // and a summons, which it wouldn't remember (the Confessor rework).
                    return (!isOut || path.Summoned) ? 1.0 : 1.0 - cardDoubles[cardIdx * 2];
                }
                if (cardInts[off + 3] == personIdx)
                {
                    // Someone else's word on a person's night (a witness) stays hard.
                    if (!quoted && cardInts[off + 2] != personIdx)
                    {
                        return !isOut ? 1.0 : 0.0;
                    }
                    // A person's own word: a good one out on a hidden gift or a secret (or a
                    // Sleepwalker) may still say "home"; an evil one may be covering a night out.
                    if (!quoted && currentAlign == AlignGood)
                    {
                        if (path.Summoned)
                        {
                            return 1.0;  // a summoned good person sincerely believes it stayed home
                        }
                        // The card's own good out-rate: GoodOwnAlibiOut, higher while an excuse
                        // for a caught lie stands (LiveAssessment._mark_excuses, packed second).
                        return !isOut ? 1.0 : OwnHomeOutRate(cardIdx, off, cardInts, cardDoubles);
                    }
                    // Anyone at home says "home"; one out who is evil says it too (it's hiding
                    // something); a good person out, told on by another, rarely would (Michael,
                    // Nov 30: what a person would reason, not the game's own rates).
                    return isOut ? (currentAlign != AlignGood ? 1.0 : 0.3) : 1.0;
                }
                return 1.0;
            }
            case KindRefusal:
            {
                // At home the good and the evil refuse alike; out, it reads like their own
                // "home" (the good at the card's out-rate; the evil always would), at the card's power.
                // A summoned good person believes it stayed home (LiveActivity._observed).
                if (cardInts[off + 3] != personIdx || !isOut || (path.Summoned && currentAlign == AlignGood))
                {
                    return 1.0;
                }
                double refusalBase = currentAlign == AlignGood ? OwnHomeOutRate(cardIdx, off, cardInts, cardDoubles) : 1.0;
                return Math.Pow(refusalBase, cardDoubles[cardIdx * 2]);
            }
            case KindReport:
            {
                int roleCode = cardInts[off + 7];
                int src = cardInts[off + 2];
                if (roleCode == MoveRoleConfessor)
                {
                    // It walked to the meeting place's block, and the good soul it names was there.
                    int cfBlk = cardInts[off + 11];
                    if (cfBlk < 0)
                    {
                        return 1.0;
                    }
                    if (src == personIdx)
                    {
                        return currentAlign == AlignGood ? ((isOut && path.LastBlock == cfBlk) ? 1.0 : 0.0) : 1.0;
                    }
                    if (cardInts[off + 16] == personIdx)
                    {
                        double cfErr = cardDoubles[cardIdx * 2 + 1];
                        return path.HasBlock(cfBlk) ? 1.0 - cfErr : cfErr;
                    }
                    return 1.0;
                }
                if (roleCode == MoveRoleWarden && src == personIdx)
                {
                    int blk = cardInts[off + 10];
                    return currentAlign == AlignGood ? ((isOut && blk >= 0 && path.LastBlock == blk) ? 1.0 : 0.0) : 1.0;
                }
                if (roleCode == MoveRoleMedium && src == personIdx)
                {
                    int blk = cardInts[off + 11];
                    return currentAlign == AlignGood ? ((isOut && blk >= 0 && path.LastBlock == blk) ? 1.0 : 0.0) : 1.0;
                }
                if (roleCode == MoveRoleLamplighter && src == personIdx && (flags & FlagDutyOnly) != 0)
                {
                    return currentAlign == AlignGood ? (path.IsLampTour ? 1.0 : 0.0) : 1.0;
                }
                if (roleCode == MoveRoleMonitor && src != personIdx && (flags & FlagDutyOnly) == 0 && cardInts[off + 17] == 0)
                {
                    double monErr = cardDoubles[cardIdx * 2 + 1];
                    return path.HasBlock(cardInts[off + 11]) ? monErr : (1.0 - monErr);
                }
                if (roleCode == MoveRoleNightwatch)
                {
                    int blk = cardInts[off + 11];
                    if (src == personIdx)
                    {
                        return currentAlign == AlignGood ? ((isOut && blk >= 0 && path.LastBlock == blk) ? 1.0 : 0.0) : 1.0;
                    }
                    if ((flags & FlagDutyOnly) != 0 || WatchSilentOn(off, personBit, cardInts))
                    {
                        return 1.0;
                    }
                    double nwErr = ChanceFor(cardIdx, off, personBit, cardInts, cardDoubles);
                    bool inPath = !hidden && path.HasBlock(blk);
                    bool inSeen = (cardInts[off + 6] & personBit) != 0;
                    return (inPath == inSeen) ? (1.0 - nwErr) : nwErr;
                }
                return 1.0;
            }
            case KindTrace:
            {
                return 1.0;
            }
            default:
                return 1.0;
        }
    }

    public static double ComputeSingleLikelihood(
        int personIdx,
        int alignCode,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles)
    {
        int cardCount = cardInts.Length / CardStride;
        var nights = new List<int>(8);
        var relevantIndices = new List<int>(cardCount);
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            if (IsRelevantCard(cardInts[off], cardInts[off + 7]))
            {
                relevantIndices.Add(c);
                int night = cardInts[off + 9];
                if (night >= 0 && !nights.Contains(night))
                {
                    nights.Add(night);
                }
            }
        }

        var reportsByNight = BuildReportsByNight(nights, relevantIndices, cardInts);
        return ComputePersonLikelihoodCore(
            personIdx,
            alignCode,
            nights,
            reportsByNight,
            personHomes,
            personDeathBeforeNight,
            demonAttackEvents,
            hasCurse,
            curseFrom,
            curseUntil,
            cardInts,
            cardDoubles,
            cardCount);
    }

    /// <summary>
    /// Computes (good, minion, demon, [converted]) likelihoods for ALL N people in one pass.
    /// Stride is 4 doubles per person if includeConverted is true, else 3 doubles per person.
    /// </summary>
    public static double[] ComputeAllProfiles(
        bool includeConverted,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles) =>
        ComputeAllProfilesForMask(
            includeConverted, personHomes, personDeathBeforeNight, demonAttackEvents,
            hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, -1);

    /// <summary>
    /// Computes (good, minion, demon, [converted]) likelihoods for people whose bit is set in
    /// <paramref name="personMask"/> (-1 = all people). Unselected slots stay 0.
    /// Builds nightPrep identically to ComputeAllProfiles so NightEnvCache hits bit-for-bit.
    /// </summary>
    public static double[] ComputeAllProfilesForMask(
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
        int nPeople = personHomes.Length;
        int stride = includeConverted ? 4 : 3;
        double[] outBuf = new double[nPeople * stride];
        int cardCount = cardInts.Length / CardStride;

        var nights = new List<int>(8);
        var relevantIndices = new List<int>(cardCount);
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            if (IsRelevantCard(cardInts[off], cardInts[off + 7]))
            {
                relevantIndices.Add(c);
                int night = cardInts[off + 9];
                if (night >= 0 && !nights.Contains(night))
                {
                    nights.Add(night);
                }
            }
        }

        var reportsByNight = BuildReportsByNight(nights, relevantIndices, cardInts);
        var nightPrep = (SolverContext.NightSliceCacheEnabled && nights.Count > 0)
            ? BuildNightPrepared(nights, reportsByNight, personHomes, personDeathBeforeNight, demonAttackEvents, cardInts, cardDoubles, cardCount)
            : null;
        int statPeople = nightPrep != null ? (nPeople < 32 ? nPeople : 32) : 0;

        void EvalPerson(int p)
        {
            int b = p * stride;
            int pHits = 0;
            int pMisses = 0;
            outBuf[b] = ComputePersonLikelihoodCore(
                p, AlignGood, nights, reportsByNight, personHomes, personDeathBeforeNight,
                demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount, nightPrep, ref pHits, ref pMisses);
            outBuf[b + 1] = ComputePersonLikelihoodCore(
                p, AlignMinion, nights, reportsByNight, personHomes, personDeathBeforeNight,
                demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount, nightPrep, ref pHits, ref pMisses);
            outBuf[b + 2] = ComputePersonLikelihoodCore(
                p, AlignDemon, nights, reportsByNight, personHomes, personDeathBeforeNight,
                demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount, nightPrep, ref pHits, ref pMisses);
            if (includeConverted)
            {
                outBuf[b + 3] = ComputePersonLikelihoodCore(
                    p, AlignConverted, nights, reportsByNight, personHomes, personDeathBeforeNight,
                    demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount, nightPrep, ref pHits, ref pMisses);
            }
            if (nightPrep != null && p < 32)
            {
                _sliceStatBuf[p * 16] = pHits;
                _sliceStatBuf[p * 16 + 1] = pMisses;
            }
        }

        if (personMask == -1)
        {
            if (nPeople >= 4 && relevantIndices.Count >= 8)
            {
                System.Threading.Tasks.Parallel.For(0, nPeople, EvalPerson);
            }
            else
            {
                for (int p = 0; p < nPeople; p++)
                {
                    EvalPerson(p);
                }
            }
        }
        else
        {
            int active = 0;
            for (int p = 0; p < nPeople; p++)
            {
                if ((personMask & (1 << p)) != 0)
                {
                    active++;
                }
            }
            if (active >= 4 && relevantIndices.Count >= 8)
            {
                System.Threading.Tasks.Parallel.For(0, nPeople, p =>
                {
                    if ((personMask & (1 << p)) != 0)
                    {
                        EvalPerson(p);
                    }
                });
            }
            else
            {
                for (int p = 0; p < nPeople; p++)
                {
                    if ((personMask & (1 << p)) != 0)
                    {
                        EvalPerson(p);
                    }
                }
            }
        }

        if (nightPrep != null)
        {
            long totHits = 0;
            long totMisses = 0;
            for (int p = 0; p < statPeople; p++)
            {
                if (personMask == -1 || (personMask & (1 << p)) != 0)
                {
                    totHits += _sliceStatBuf[p * 16];
                    totMisses += _sliceStatBuf[p * 16 + 1];
                }
            }
            SolverContext.AddNightSliceStats(totHits, totMisses);
        }

        return outBuf;
    }

    /// <summary>
    /// Each person's movement likelihood as a good holder of Unrequited (burdens prototype;
    /// sim/burdens.gd unrequited_visit). Their good profiles as usual, but the ordinary one also
    /// visits the beloved: a visit on visitChance of nights, forced the night after a missed
    /// one (once they've visited at all), run forward over every night from the first to the
    /// last one any card is about (a night with no card weighs 1). A visit is the way to the
    /// beloved's block, home when it is theirs, the hill once the beloved is dead; any other
    /// night the ordinary paths, without a claimed walk's raised rate (the visits are what
    /// explain it here). The beloved is anyone else, equally likely, or the one the person's
    /// own Unrequited claim names (slot 16). Summed over the beloved and the evening haunt.
    /// </summary>
    public static double[] ComputeUnrequitedProfiles(
        double visitChance,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        int[] cardInts,
        double[] cardDoubles) =>
        ComputeUnrequitedProfilesForMask(
            visitChance, personHomes, personDeathBeforeNight, demonAttackEvents, cardInts, cardDoubles, -1);

    /// <summary>Same as ComputeUnrequitedProfiles, evaluating only people whose bit is set in <paramref name="personMask"/> (-1 = all).</summary>
    public static double[] ComputeUnrequitedProfilesForMask(
        double visitChance,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        int[] cardInts,
        double[] cardDoubles,
        int personMask)
    {
        int nPeople = personHomes.Length;
        double[] outBuf = new double[nPeople];
        int cardCount = cardInts.Length / CardStride;
        var nights = new List<int>(8);
        var relevantIndices = new List<int>(cardCount);
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            if (IsRelevantCard(cardInts[off], cardInts[off + 7]))
            {
                relevantIndices.Add(c);
                int night = cardInts[off + 9];
                if (night >= 0 && !nights.Contains(night))
                {
                    nights.Add(night);
                }
            }
        }
        var reportsByNight = BuildReportsByNight(nights, relevantIndices, cardInts);
        for (int p = 0; p < nPeople; p++)
        {
            if (personMask != -1 && (personMask & (1 << p)) == 0)
            {
                continue;
            }
            _unrequitedWorld = true;
            try
            {
                outBuf[p] = UnrequitedLikelihood(p, visitChance, nights, reportsByNight, personHomes, personDeathBeforeNight,
                    demonAttackEvents, cardInts, cardDoubles, cardCount);
            }
            finally
            {
                _unrequitedWorld = false;
            }
        }
        return outBuf;
    }

    public static double UnrequitedLikelihood(
        int personIdx,
        double visitChance,
        List<int> nights,
        int[][] reportsByNight,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        int[] cardInts,
        double[] cardDoubles,
        int cardCount)
    {
        Span<int> profKinds = stackalloc int[3];
        Span<double> profWeights = stackalloc double[3];
        BuildProfileWeights(personIdx, AlignGood, cardInts, cardDoubles, cardCount, profKinds, profWeights, out int profCount, out int roleCode);
        int nPeople = personHomes.Length;
        int nNights = nights.Count;
        int home = personHomes[personIdx];

        // The beloved: the one the person's own unquoted Unrequited claim names, else anyone.
        int named = -1;
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int flags = cardInts[off + 1];
            if (cardInts[off] == KindSecretClaim && (flags & FlagQuoted) == 0 && (flags & FlagClaimWalks) != 0
                && cardInts[off + 2] == personIdx && cardInts[off + 3] == personIdx
                && cardInts[off + 16] >= 0 && cardInts[off + 16] < nPeople && cardInts[off + 16] != personIdx)
            {
                named = cardInts[off + 16];
                break;
            }
        }
        // An announced spell break (Burdens.spell_breaks, slot 17: the meeting's day) stops the
        // visits from that night on: the holder walks as anyone does (Codex, #547).
        int breakNight = int.MaxValue;
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            if (cardInts[off] == KindSecretClaim && (cardInts[off + 1] & FlagQuoted) == 0
                && cardInts[off + 2] == personIdx && cardInts[off + 3] == personIdx && cardInts[off + 17] >= 0)
            {
                breakNight = Math.Min(breakNight, cardInts[off + 17]);
            }
        }
        var beloveds = new List<int>(nPeople);
        if (named >= 0)
        {
            beloveds.Add(named);
        }
        else
        {
            for (int b = 0; b < nPeople; b++)
            {
                if (b != personIdx)
                    beloveds.Add(b);
            }
        }
        int nB = beloveds.Count;
        int maxNight = -1;
        for (int n = 0; n < nNights; n++)
        {
            maxNight = Math.Max(maxNight, nights[n]);
        }

        double total = 0.0;
        for (int pr = 0; pr < profCount; pr++)
        {
            int profKind = profKinds[pr];
            double profW = profWeights[pr];
            bool visits = profKind == ProfOrdinary;
            // [night][evening] sums: the profile's paths, and (visits) each beloved's visit.
            double[][] ord = new double[nNights][];
            double[][][]? vis = visits ? new double[nNights][][] : null;
            for (int n = 0; n < nNights; n++)
            {
                int night = nights[n];
                int[] nightCards = reportsByNight[n];
                var paths = BuildProfilePaths(personIdx, night, profKind, roleCode, personHomes, personDeathBeforeNight,
                    demonAttackEvents, cardInts, cardDoubles, cardCount, visits);
                ord[n] = new double[BlockCount];
                for (int e = 0; e < BlockCount; e++)
                {
                    double sum = 0.0;
                    for (int pi = 0; pi < paths.Count; pi++)
                    {
                        double pv = paths[pi].Weight;
                        FaceReset();
                        for (int ci = 0; ci < nightCards.Length; ci++)
                            pv *= Observed(nightCards[ci], cardInts, cardDoubles, personIdx, e, paths[pi], AlignGood, AlignGood);
                        pv *= FaceClose();
                        sum += pv;
                    }
                    ord[n][e] = sum;
                }
                if (!visits || vis == null)
                    continue;
                vis[n] = new double[nB][];
                for (int bi = 0; bi < nB; bi++)
                {
                    int b = beloveds[bi];
                    PathSpec path = night >= personDeathBeforeNight[personIdx] ? PathSpec.StayHome(1.0)
                        : night >= personDeathBeforeNight[b] ? PathSpec.Route(home, BlockHill, 1.0)
                        : PathSpec.Route(home, personHomes[b], 1.0);
                    var visitPaths = new List<PathSpec>(4) { path };
                    AddSummons(visitPaths, personIdx, night, home, personDeathBeforeNight, cardInts, cardDoubles, cardCount);
                    vis[n][bi] = new double[BlockCount];
                    for (int e = 0; e < BlockCount; e++)
                    {
                        double sum = 0.0;
                        for (int pi = 0; pi < visitPaths.Count; pi++)
                        {
                            double pv = visitPaths[pi].Weight;
                            FaceReset();
                            for (int ci = 0; ci < nightCards.Length; ci++)
                                pv *= Observed(nightCards[ci], cardInts, cardDoubles, personIdx, e, visitPaths[pi], AlignGood, AlignGood);
                            pv *= FaceClose();
                            sum += pv;
                        }
                        vis[n][bi][e] = sum;
                    }
                }
            }
            for (int haunt = 0; haunt < BlockCount; haunt++)
            {
                double w0 = profW / (double)BlockCount;
                if (!visits || vis == null)
                {
                    double weight = w0;
                    for (int n = 0; n < nNights; n++)
                    {
                        double sum = 0.0;
                        for (int e = 0; e < BlockCount; e++)
                            sum += (e == haunt ? 0.7 : 0.1) * ord[n][e];
                        weight *= sum;
                    }
                    total += weight;
                    continue;
                }
                double[] foN = new double[nNights];
                for (int n = 0; n < nNights; n++)
                {
                    double sum = 0.0;
                    for (int e = 0; e < BlockCount; e++)
                        sum += (e == haunt ? 0.7 : 0.1) * ord[n][e];
                    foN[n] = sum;
                }
                double acc = 0.0;
                for (int bi = 0; bi < nB; bi++)
                {
                    // Forward over nights 0..maxNight: never visited yet, visited last night,
                    // missed last night after a visit (so tonight's visit is forced).
                    double sN = 1.0, sV = 0.0, sM = 0.0;
                    for (int night = 0; night <= maxNight; night++)
                    {
                        int n = nights.IndexOf(night);
                        double fo = 1.0, fv = 1.0;
                        if (n >= 0)
                        {
                            fo = foN[n];
                            fv = 0.0;
                            for (int e = 0; e < BlockCount; e++)
                                fv += (e == haunt ? 0.7 : 0.1) * vis[n][bi][e];
                        }
                        if (night >= breakNight)
                        {
                            sN = (sN + sV + sM) * fo;
                            sV = 0.0;
                            sM = 0.0;
                            continue;
                        }
                        if (roleCode == MoveRoleSexton && SextonTolled(personIdx, night, cardInts, cardCount))
                        {
                            // The toll walk comes first (world_night.gd), and a holder already out
                            // doesn't visit (Burdens.unrequited_visit): no visit tonight, and a
                            // visit that was due stays due (Codex on #562).
                            double tN = sN * fo;
                            double tM = (sV + sM) * fo;
                            sN = tN;
                            sV = 0.0;
                            sM = tM;
                            continue;
                        }
                        double nN = sN * (1.0 - visitChance) * fo;
                        double nV = (sN * visitChance + sV * visitChance + sM) * fv;
                        double nM = sV * (1.0 - visitChance) * fo;
                        sN = nN;
                        sV = nV;
                        sM = nM;
                    }
                    acc += sN + sV + sM;
                }
                total += w0 * acc / nB;
            }
        }
        return total;
    }

    private static int[][] BuildReportsByNight(List<int> nights, List<int> relevantIndices, int[] cardInts)
    {
        int nNights = nights.Count;
        int[][] reportsByNight = new int[nNights][];
        var seenInc = new List<int>(16);
        var reports = new List<int>(16);

        for (int ni = 0; ni < nNights; ni++)
        {
            int night = nights[ni];
            seenInc.Clear();
            reports.Clear();
            for (int r = 0; r < relevantIndices.Count; r++)
            {
                int c = relevantIndices[r];
                int off = c * CardStride;
                if (cardInts[off + 9] != night)
                {
                    continue;
                }
                int incTok = cardInts[off + 15];
                if (!seenInc.Contains(incTok))
                {
                    seenInc.Add(incTok);
                    reports.Add(c);
                }
            }
            reportsByNight[ni] = reports.Count > 0 ? reports.ToArray() : Array.Empty<int>();
        }
        return reportsByNight;
    }

    private sealed class NightSlicePrep
    {
        public SolverContext.NightEnvBucket[] Buckets = Array.Empty<SolverContext.NightEnvBucket>();
        public int[] MediumVictimMasks = Array.Empty<int>();
        public int[] SextonTolledMasks = Array.Empty<int>();
        public long[] ClaimWalkRateBits = Array.Empty<long>(); // [ni * nPeople + p]
        public int[] GiftRepDests = Array.Empty<int>();        // [(ni * nPeople + p) * 4 + slot], slot: 0=NW(1),1=Warden(2),2=Medium(5),3=Confessor(9)
        public int NPeople;
        public int NNights;
    }

    private static readonly NightSlicePrep _nightPrepScratch = new();
    private static readonly int[] _scratchDemonSlice = new int[5];
    private static int[] _scratchNcInts = new int[256];
    private static double[] _scratchNcDbls = new double[32];
    private static readonly List<int> _scratchSummons = new(16);
    // Cache-line padded per-person slice stats written once per EvalPerson(p) and summed after Parallel.For.
    private static readonly int[] _sliceStatBuf = new int[32 * 16];

    internal static void ClearNightPrepScratch()
    {
        Array.Clear(_nightPrepScratch.Buckets, 0, _nightPrepScratch.Buckets.Length);
        _scratchSummons.Clear();
    }

    private static int HashIntArray(int[] arr)
    {
        unchecked
        {
            int h = 17 + arr.Length;
            for (int i = 0; i < arr.Length; i++) h = h * 31 + arr[i];
            return h;
        }
    }

    private static int FindNightIndex(List<int> nights, int target)
    {
        for (int i = 0; i < nights.Count; i++)
        {
            if (nights[i] == target) return i;
        }
        return -1;
    }

    private static NightSlicePrep BuildNightPrepared(
        List<int> nights,
        int[][] reportsByNight,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        int[] cardInts,
        double[] cardDoubles,
        int cardCount)
    {
        int nPeople = personHomes.Length;
        int nNights = nights.Count;
        var prep = _nightPrepScratch;
        prep.NPeople = nPeople;
        prep.NNights = nNights;
        if (prep.Buckets.Length < nNights) prep.Buckets = new SolverContext.NightEnvBucket[nNights];
        if (prep.MediumVictimMasks.Length < nNights) prep.MediumVictimMasks = new int[nNights];
        if (prep.SextonTolledMasks.Length < nNights) prep.SextonTolledMasks = new int[nNights];
        int cwNeed = nNights * nPeople;
        if (prep.ClaimWalkRateBits.Length < cwNeed) prep.ClaimWalkRateBits = new long[cwNeed];
        int grdNeed = cwNeed * 4;
        if (prep.GiftRepDests.Length < grdNeed) prep.GiftRepDests = new int[grdNeed];

        long stayHomeBits = BitConverter.DoubleToInt64Bits(StayHomeWalk);
        for (int ni = 0; ni < nNights; ni++)
        {
            prep.SextonTolledMasks[ni] = 0;
        }
        for (int i = 0; i < cwNeed; i++)
        {
            prep.ClaimWalkRateBits[i] = stayHomeBits;
        }
        for (int i = 0; i < grdNeed; i++)
        {
            prep.GiftRepDests[i] = -1;
        }

        // Single pass over cardInts for summons, SextonTolledMasks, GiftRepDests, and ClaimWalkRateBits.
        _scratchSummons.Clear();
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int kind = cardInts[off];
            if (kind == KindSummon)
            {
                _scratchSummons.Add(c);
                continue;
            }
            int flags = cardInts[off + 1];
            if ((flags & FlagQuoted) != 0) continue;

            if (kind == KindReport)
            {
                int rc = cardInts[off + 7];
                int srcP = cardInts[off + 2];
                if (srcP < 0 || srcP >= nPeople) continue;
                if (rc == MoveRoleSexton)
                {
                    int sNi = FindNightIndex(nights, cardInts[off + 17]);
                    if (sNi >= 0)
                    {
                        prep.SextonTolledMasks[sNi] |= 1 << srcP;
                    }
                }
                int slot = rc switch
                {
                    MoveRoleNightwatch => 0,
                    MoveRoleWarden => 1,
                    MoveRoleMedium => 2,
                    MoveRoleConfessor => 3,
                    _ => -1,
                };
                if (slot >= 0)
                {
                    int rNi = FindNightIndex(nights, cardInts[off + 9]);
                    if (rNi >= 0)
                    {
                        int gIdx = (rNi * nPeople + srcP) * 4 + slot;
                        if (prep.GiftRepDests[gIdx] < 0)
                        {
                            int blkSlot = rc == MoveRoleWarden ? 10 : 11;
                            if (cardInts[off + blkSlot] >= 0)
                            {
                                prep.GiftRepDests[gIdx] = cardInts[off + blkSlot];
                            }
                        }
                    }
                }
            }
            else if (kind == KindSecretClaim && (flags & FlagClaimWalks) != 0)
            {
                int subj = cardInts[off + 3];
                if (subj >= 0 && subj < nPeople)
                {
                    int fromN = cardInts[off + 18];
                    int toN = cardInts[off + 19];
                    double candR = SolverBridge.GodotLerpf(StayHomeWalk, 0.55, cardDoubles[c * 2]);
                    long candBits = BitConverter.DoubleToInt64Bits(candR);
                    for (int ni = 0; ni < nNights; ni++)
                    {
                        int nt = nights[ni];
                        if (nt >= fromN && nt <= toN)
                        {
                            int idx = ni * nPeople + subj;
                            double curR = BitConverter.Int64BitsToDouble(prep.ClaimWalkRateBits[idx]);
                            if (candR > curR)
                            {
                                prep.ClaimWalkRateBits[idx] = candBits;
                            }
                        }
                    }
                }
            }
        }

        int homesHash = HashIntArray(personHomes);
        int deathsHash = HashIntArray(personDeathBeforeNight);

        // Parse leading demon attack header once (matches BuildProfilePaths).
        int hMinion = 250;
        int hMinionItself = -1;
        int hDelayed = 0;
        int homeNights = 0;
        int headerEnd = 0;
        for (int h = 0; h + 1 < demonAttackEvents.Length && demonAttackEvents[h] > -10 && demonAttackEvents[h] < 0; h += 2)
        {
            if (demonAttackEvents[h] == -3) hMinion = demonAttackEvents[h + 1];
            else if (demonAttackEvents[h] == -4) hMinionItself = demonAttackEvents[h + 1];
            else if (demonAttackEvents[h] == -2) hDelayed = demonAttackEvents[h + 1];
            else if (demonAttackEvents[h] == -5) homeNights = demonAttackEvents[h + 1];
            headerEnd = h + 2;
        }
        bool delayedDemon = hDelayed > 0;

        for (int ni = 0; ni < nNights; ni++)
        {
            int night = nights[ni];
            int matchKey = delayedDemon ? -(night + 10) : night;
            int foundVictim = -2;
            for (int e = headerEnd; e + 1 < demonAttackEvents.Length; e += 2)
            {
                if (demonAttackEvents[e] == matchKey)
                {
                    foundVictim = demonAttackEvents[e + 1];
                    break;
                }
            }
            int homeBit = (night >= 0 && night < 31 && (homeNights & (1 << night)) != 0) ? 1 : 0;
            _scratchDemonSlice[0] = hMinion;
            _scratchDemonSlice[1] = hMinionItself;
            _scratchDemonSlice[2] = hDelayed;
            _scratchDemonSlice[3] = homeBit;
            _scratchDemonSlice[4] = foundVictim;
            int demonHash;
            unchecked
            {
                demonHash = 17 + 5;
                for (int i = 0; i < 5; i++) demonHash = demonHash * 31 + _scratchDemonSlice[i];
            }

            // Medium victim mask: which people are dead before `night` and were attacked by the demon on deathNight - 1.
            int medMask = 0;
            for (int p = 0; p < nPeople; p++)
            {
                if (night < personDeathBeforeNight[p]) continue;
                for (int e = 0; e + 1 < demonAttackEvents.Length; e += 2)
                {
                    if (demonAttackEvents[e + 1] == p && demonAttackEvents[e] + 1 == personDeathBeforeNight[p])
                    {
                        medMask |= 1 << p;
                        break;
                    }
                }
            }
            prep.MediumVictimMasks[ni] = medMask;

            // Night cards (reportsByNight[ni]) + KindSummon cards (for night >= 1).
            int[] rCards = reportsByNight[ni];
            int sCount = night >= 1 ? _scratchSummons.Count : 0;
            int totalC = rCards.Length + sCount;
            int intLen = totalC * CardStride;
            int dblLen = totalC * 2;
            if (_scratchNcInts.Length < intLen) _scratchNcInts = new int[intLen * 2];
            if (_scratchNcDbls.Length < dblLen) _scratchNcDbls = new double[dblLen * 2];
            int ch;
            unchecked
            {
                ch = 17 + totalC;
                for (int i = 0; i < rCards.Length; i++)
                {
                    int src = rCards[i];
                    int sOff = src * CardStride;
                    int dOff = i * CardStride;
                    for (int k = 0; k < CardStride; k++)
                    {
                        int v = (k == 8 || k == 15) ? 0 : cardInts[sOff + k];
                        _scratchNcInts[dOff + k] = v;
                        ch = ch * 31 + v;
                    }
                    double d0 = cardDoubles[src * 2];
                    double d1 = cardDoubles[src * 2 + 1];
                    _scratchNcDbls[i * 2] = d0;
                    _scratchNcDbls[i * 2 + 1] = d1;
                    long b0 = BitConverter.DoubleToInt64Bits(d0);
                    long b1 = BitConverter.DoubleToInt64Bits(d1);
                    ch = ch * 31 + (int)(b0 ^ (b0 >> 32));
                    ch = ch * 31 + (int)(b1 ^ (b1 >> 32));
                }
                for (int si = 0; si < sCount; si++)
                {
                    int src = _scratchSummons[si];
                    int sOff = src * CardStride;
                    int dstIdx = rCards.Length + si;
                    int dOff = dstIdx * CardStride;
                    for (int k = 0; k < CardStride; k++)
                    {
                        int v = (k == 8 || k == 15) ? 0 : cardInts[sOff + k];
                        _scratchNcInts[dOff + k] = v;
                        ch = ch * 31 + v;
                    }
                    double d0 = cardDoubles[src * 2];
                    double d1 = cardDoubles[src * 2 + 1];
                    _scratchNcDbls[dstIdx * 2] = d0;
                    _scratchNcDbls[dstIdx * 2 + 1] = d1;
                    long b0 = BitConverter.DoubleToInt64Bits(d0);
                    long b1 = BitConverter.DoubleToInt64Bits(d1);
                    ch = ch * 31 + (int)(b0 ^ (b0 >> 32));
                    ch = ch * 31 + (int)(b1 ^ (b1 >> 32));
                }
            }

            var envKey = new SolverContext.NightEnvKey(
                night,
                personHomes, homesHash,
                personDeathBeforeNight, deathsHash,
                _scratchDemonSlice, demonHash,
                _scratchNcInts, intLen,
                _scratchNcDbls, dblLen,
                ch);
            prep.Buckets[ni] = SolverContext.GetOrCreateNightEnvBucket(in envKey, nPeople);
        }
        return prep;
    }

    private static double ComputePersonLikelihoodCore(
        int personIdx,
        int alignCode,
        List<int> nights,
        int[][] reportsByNight,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles,
        int cardCount)
    {
        int _dh = 0, _dm = 0;
        return ComputePersonLikelihoodCore(
            personIdx, alignCode, nights, reportsByNight, personHomes, personDeathBeforeNight,
            demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount, null, ref _dh, ref _dm);
    }

    private static double ComputePersonLikelihoodCore(
        int personIdx,
        int alignCode,
        List<int> nights,
        int[][] reportsByNight,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles,
        int cardCount,
        NightSlicePrep? nightPrep,
        ref int localHits,
        ref int localMisses)
    {
        Span<int> profKinds = stackalloc int[3];
        Span<double> profWeights = stackalloc double[3];
        BuildProfileWeights(personIdx, alignCode, cardInts, cardDoubles, cardCount, profKinds, profWeights, out int profCount, out int roleCode);

        int nNights = nights.Count;
        if (nightPrep != null)
        {
            int nPeople = nightPrep.NPeople;
            Span<SolverContext.NightSliceVal> nightVals = nNights <= 16
                ? stackalloc SolverContext.NightSliceVal[nNights]
                : new SolverContext.NightSliceVal[nNights];
            int giftSlot = roleCode switch
            {
                MoveRoleNightwatch => 0,
                MoveRoleWarden => 1,
                MoveRoleMedium => 2,
                MoveRoleConfessor => 3,
                _ => -1,
            };
            double totalC = 0.0;
            for (int pr = 0; pr < profCount; pr++)
            {
                int profKind = profKinds[pr];
                double profW = profWeights[pr];
                for (int n = 0; n < nNights; n++)
                {
                    int night = nights[n];
                    int currentAlign = alignCode;
                    if (alignCode == AlignConverted)
                    {
                        int nightTick = night * 4 + 3;
                        currentAlign = (hasCurse && nightTick >= curseFrom && nightTick < curseUntil) ? AlignMinion : AlignGood;
                    }
                    int effProfKind = (alignCode == AlignConverted && currentAlign == AlignMinion) ? ProfMinion : profKind;
                    int sexBit = (nightPrep.SextonTolledMasks[n] & (1 << personIdx)) != 0 ? 1 : 0;
                    int medMask = (effProfKind == ProfGift && roleCode == MoveRoleMedium) ? nightPrep.MediumVictimMasks[n] : 0;
                    int giftRepDest = (effProfKind == ProfGift && giftSlot >= 0) ? nightPrep.GiftRepDests[(n * nPeople + personIdx) * 4 + giftSlot] : -1;
                    long extraRateBits = effProfKind == ProfOrdinary ? nightPrep.ClaimWalkRateBits[n * nPeople + personIdx] : 0L;

                    var pDict = nightPrep.Buckets[n].ByPerson[personIdx];
                    var pKey = new SolverContext.PersonSliceKey(
                        alignCode, currentAlign, effProfKind, roleCode,
                        giftRepDest, sexBit, medMask, extraRateBits);

                    if (pDict.TryGetValue(pKey, out SolverContext.NightSliceVal cached))
                    {
                        localHits++;
                        nightVals[n] = cached;
                        continue;
                    }
                    localMisses++;

                    var paths = BuildProfilePaths(
                        personIdx, night, effProfKind, roleCode, personHomes, personDeathBeforeNight,
                        demonAttackEvents, cardInts, cardDoubles, cardCount);
                    int pathCount = paths.Count;
                    int[] nightCards = reportsByNight[n];
                    double[][] tablesE = new double[BlockCount][];
                    for (int e = 0; e < BlockCount; e++)
                    {
                        double[] products = new double[pathCount];
                        for (int pi = 0; pi < pathCount; pi++)
                        {
                            PathSpec path = paths[pi];
                            double p = path.Weight;
                            FaceReset();
                            for (int ci = 0; ci < nightCards.Length; ci++)
                            {
                                p *= Observed(nightCards[ci], cardInts, cardDoubles, personIdx, e, path, currentAlign, alignCode);
                            }
                            p *= FaceClose();
                            products[pi] = p;
                        }
                        tablesE[e] = products;
                    }
                    double h0 = 0.0, h1 = 0.0, h2 = 0.0, h3 = 0.0, h4 = 0.0;
                    for (int haunt = 0; haunt < BlockCount; haunt++)
                    {
                        double sum = 0.0;
                        for (int e = 0; e < BlockCount; e++)
                        {
                            double eveningP = e == haunt ? 0.7 : 0.1;
                            double[] prods = tablesE[e];
                            for (int pi = 0; pi < prods.Length; pi++)
                            {
                                sum += eveningP * prods[pi];
                            }
                        }
                        switch (haunt)
                        {
                            case 0: h0 = sum; break;
                            case 1: h1 = sum; break;
                            case 2: h2 = sum; break;
                            case 3: h3 = sum; break;
                            default: h4 = sum; break;
                        }
                    }
                    var val = new SolverContext.NightSliceVal(h0, h1, h2, h3, h4);
                    pDict[pKey] = val;
                    nightVals[n] = val;
                }

                // Exact haunt -> night contraction order matching uncached path.
                for (int haunt = 0; haunt < BlockCount; haunt++)
                {
                    double weight = profW / (double)BlockCount;
                    for (int n = 0; n < nNights; n++)
                    {
                        weight *= nightVals[n].Get(haunt);
                    }
                    totalC += weight;
                }
            }
            return totalC;
        }

        double[][][] tables = new double[nNights][][];
        for (int n = 0; n < nNights; n++)
        {
            tables[n] = new double[BlockCount][];
        }

        double total = 0.0;
        for (int pr = 0; pr < profCount; pr++)
        {
            int profKind = profKinds[pr];
            double profW = profWeights[pr];

            for (int n = 0; n < nNights; n++)
            {
                int night = nights[n];
                int currentAlign = alignCode;
                if (alignCode == AlignConverted)
                {
                    int nightTick = night * 4 + 3;
                    currentAlign = (hasCurse && nightTick >= curseFrom && nightTick < curseUntil) ? AlignMinion : AlignGood;
                }
                int effProfKind = (alignCode == AlignConverted && currentAlign == AlignMinion) ? ProfMinion : profKind;
                var paths = BuildProfilePaths(
                    personIdx, night, effProfKind, roleCode, personHomes, personDeathBeforeNight,
                    demonAttackEvents, cardInts, cardDoubles, cardCount);
                int pathCount = paths.Count;
                int[] nightCards = reportsByNight[n];

                for (int e = 0; e < BlockCount; e++)
                {
                    double[] products = new double[pathCount];
                    for (int pi = 0; pi < pathCount; pi++)
                    {
                        PathSpec path = paths[pi];
                        double p = path.Weight;
                        FaceReset();
                        for (int ci = 0; ci < nightCards.Length; ci++)
                        {
                            p *= Observed(nightCards[ci], cardInts, cardDoubles, personIdx, e, path, currentAlign, alignCode);
                        }
                        p *= FaceClose();
                        products[pi] = p;
                    }
                    tables[n][e] = products;
                }
            }

            // Exact haunt -> night -> evening -> path contraction order (lines 364-375)
            for (int haunt = 0; haunt < BlockCount; haunt++)
            {
                double weight = profW / (double)BlockCount;
                for (int n = 0; n < nNights; n++)
                {
                    double sum = 0.0;
                    for (int e = 0; e < BlockCount; e++)
                    {
                        double eveningP = e == haunt ? 0.7 : 0.1;
                        double[] prods = tables[n][e];
                        for (int pi = 0; pi < prods.Length; pi++)
                        {
                            sum += eveningP * prods[pi];
                        }
                    }
                    weight *= sum;
                }
                total += weight;
            }
        }

        return total;
    }

    public static double ComputeCrossingProbability(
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
        double[] cardDoubles)
    {
        if (sceneBlockCode == -1 || night >= personDeathBeforeNight[personIdx])
        {
            return 0.0;
        }
        int cardCount = cardInts.Length / CardStride;
        var seenInc = new List<int>(16);
        var nightObs = new List<int>(16);
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int kind = cardInts[off];
            int roleCode = cardInts[off + 7];
            if (!IsRelevantCard(kind, roleCode))
            {
                continue;
            }
            int flags = cardInts[off + 1];
            if (cardInts[off + 9] != night || kind == KindTrace || ((flags & FlagQuoted) != 0 && kind != KindAlibi))
            {
                continue;
            }
            int incTok = cardInts[off + 15];
            if (!seenInc.Contains(incTok))
            {
                seenInc.Add(incTok);
                nightObs.Add(c);
            }
        }
        int[] obsArr = nightObs.Count > 0 ? nightObs.ToArray() : Array.Empty<int>();
        return ComputeCrossingCore(
            personIdx, night, alignCode, sceneBlockCode, obsArr, personHomes, personDeathBeforeNight,
            demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount);
    }

    /// <summary>
    /// Computes scene crossing probabilities for ALL N people on (night, sceneBlockCode) in one call.
    /// Stride is 3 doubles per person (good, minion, converted) if includeConverted is true, else 2 (good, minion).
    /// </summary>
    public static double[] ComputeSceneCrossings(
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
        double[] cardDoubles)
    {
        int nPeople = personHomes.Length;
        int stride = includeConverted ? 3 : 2;
        double[] outBuf = new double[nPeople * stride];
        if (sceneBlockCode == -1)
        {
            return outBuf;
        }
        int cardCount = cardInts.Length / CardStride;
        var seenInc = new List<int>(16);
        var nightObs = new List<int>(16);
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int kind = cardInts[off];
            int roleCode = cardInts[off + 7];
            if (!IsRelevantCard(kind, roleCode))
            {
                continue;
            }
            int flags = cardInts[off + 1];
            if (cardInts[off + 9] != night || kind == KindTrace || ((flags & FlagQuoted) != 0 && kind != KindAlibi))
            {
                continue;
            }
            int incTok = cardInts[off + 15];
            if (!seenInc.Contains(incTok))
            {
                seenInc.Add(incTok);
                nightObs.Add(c);
            }
        }
        int[] obsArr = nightObs.Count > 0 ? nightObs.ToArray() : Array.Empty<int>();

        for (int p = 0; p < nPeople; p++)
        {
            int b = p * stride;
            outBuf[b] = ComputeCrossingCore(
                p, night, AlignGood, sceneBlockCode, obsArr, personHomes, personDeathBeforeNight,
                demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount);
            outBuf[b + 1] = ComputeCrossingCore(
                p, night, AlignMinion, sceneBlockCode, obsArr, personHomes, personDeathBeforeNight,
                demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount);
            if (includeConverted)
            {
                outBuf[b + 2] = ComputeCrossingCore(
                    p, night, AlignConverted, sceneBlockCode, obsArr, personHomes, personDeathBeforeNight,
                    demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount);
            }
        }
        return outBuf;
    }

    /// <summary>
    /// Computes Monitor crossing probabilities for ALL N people on (night, blockCode) in one call.
    /// Stride is 4 doubles per person (good, minion, demon, converted) if includeConverted is true,
    /// else 3 (good, minion, demon).
    /// <paramref name="excludeNobodySrc"/> (>= 0): leave out that teller's own "no one walked" report
    /// on this block, so a report weighed by these crossings isn't conditioned on itself (Codex on #829).
    /// </summary>
    public static double[] ComputeMonitorCrossings(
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
        int excludeNobodySrc = -1)
    {
        int nPeople = personHomes.Length;
        int stride = includeConverted ? 4 : 3;
        double[] outBuf = new double[nPeople * stride];
        if (blockCode == -1)
        {
            return outBuf;
        }
        int cardCount = cardInts.Length / CardStride;
        var seenInc = new List<int>(16);
        var nightObs = new List<int>(16);
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int kind = cardInts[off];
            int roleCode = cardInts[off + 7];
            if (!IsRelevantCard(kind, roleCode))
            {
                continue;
            }
            int flags = cardInts[off + 1];
            if (cardInts[off + 9] != night || kind == KindTrace || ((flags & FlagQuoted) != 0 && kind != KindAlibi))
            {
                continue;
            }
            if (excludeNobodySrc >= 0 && kind == KindReport && roleCode == MoveRoleMonitor
                && cardInts[off + 2] == excludeNobodySrc && cardInts[off + 17] == 0 && cardInts[off + 11] == blockCode)
            {
                continue;
            }
            int incTok = cardInts[off + 15];
            if (!seenInc.Contains(incTok))
            {
                seenInc.Add(incTok);
                nightObs.Add(c);
            }
        }
        int[] obsArr = nightObs.Count > 0 ? nightObs.ToArray() : Array.Empty<int>();

        for (int p = 0; p < nPeople; p++)
        {
            int b = p * stride;
            outBuf[b] = ComputeCrossingCore(
                p, night, AlignGood, blockCode, obsArr, personHomes, personDeathBeforeNight,
                demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount);
            outBuf[b + 1] = ComputeCrossingCore(
                p, night, AlignMinion, blockCode, obsArr, personHomes, personDeathBeforeNight,
                demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount);
            outBuf[b + 2] = ComputeCrossingCore(
                p, night, AlignDemon, blockCode, obsArr, personHomes, personDeathBeforeNight,
                demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount);
            if (includeConverted)
            {
                outBuf[b + 3] = ComputeCrossingCore(
                    p, night, AlignConverted, blockCode, obsArr, personHomes, personDeathBeforeNight,
                    demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount);
            }
        }
        return outBuf;
    }

    private static double ComputeCrossingCore(
        int personIdx,
        int night,
        int alignCode,
        int sceneBlockCode,
        int[] obsArr,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles,
        int cardCount)
    {
        if (sceneBlockCode == -1 || night >= personDeathBeforeNight[personIdx])
        {
            return 0.0;
        }

        Span<int> profKinds = stackalloc int[3];
        Span<double> profWeights = stackalloc double[3];
        BuildProfileWeights(personIdx, alignCode, cardInts, cardDoubles, cardCount, profKinds, profWeights, out int profCount, out int roleCode);

        int currentAlign = alignCode;
        if (alignCode == AlignConverted && hasCurse)
        {
            int nightTick = night * 4 + 3;
            currentAlign = (nightTick >= curseFrom && nightTick < curseUntil) ? AlignMinion : AlignGood;
        }

        double numCross = 0.0;
        double denAll = 0.0;

        for (int pr = 0; pr < profCount; pr++)
        {
            int pKind = (alignCode == AlignConverted && currentAlign == AlignMinion) ? ProfMinion : profKinds[pr];
            double profW = profWeights[pr];
            var paths = BuildProfilePaths(
                personIdx, night, pKind, roleCode, personHomes, personDeathBeforeNight,
                demonAttackEvents, cardInts, cardDoubles, cardCount);
            int pathCount = paths.Count;

            for (int e = 0; e < BlockCount; e++)
            {
                const double evP = 0.25;
                for (int pi = 0; pi < pathCount; pi++)
                {
                    PathSpec path = paths[pi];
                    double wP = profW * evP * path.Weight;
                    FaceReset();
                    for (int oi = 0; oi < obsArr.Length; oi++)
                    {
                        wP *= Observed(obsArr[oi], cardInts, cardDoubles, personIdx, e, path, currentAlign, alignCode);
                    }
                    wP *= FaceClose();
                    denAll += wP;
                    if (path.Out && path.HasBlock(sceneBlockCode))
                    {
                        numCross += wP;
                    }
                }
            }
        }

        if (denAll <= 1e-20)
        {
            return 0.0;
        }
        return Math.Clamp(numCross / denAll, 0.0, 1.0);
    }

    // --- 3. Joint Movement Factor Registration & World Scoring ---

    /// <summary>
    /// Deserializes a compiled movement factor from flat int[] + double[] buffers into SolverContext
    /// and returns its integer handle.
    /// metaInts layout:
    ///   [0] peopleCount (N)
    ///   [1] hasConvertedProfiles (0/1)
    ///   [2] sceneCount (S)
    ///   [3] scionSplitCount (K)
    ///   Then for each scene s in 0..S-1 (4 ints):
    ///     [victimIdx, sceneTraceCount, twoCited (0/1), hasCrossConverted (0/1)]
    ///   Then for each scion split k in 0..K-1:
    ///     [executedIdx, aliveDemonMask, preSceneCount, postSceneCount]
    ///     followed by preSceneCount * 4 ints and postSceneCount * 4 ints!
    /// metaDoubles layout:
    ///   [0] tracePasserEps
    ///   [1] traceUnknownWeight
    ///   Then main profiles: ProfGood[N], ProfMinion[N], ProfDemon[N], (if hasConvertedProfiles: ProfConverted[N])
    ///   Then for each main scene: W1[N], (if twoCited: W2[N]), (if twoCited || sceneTraceCount >= 2: CrossGood[N], CrossMinion[N], (if hasCrossConverted: CrossConverted[N]))
    ///   Then for each scion split:
    ///     PreGood[N], PreMinion[N], PreDemon[N], PostGood[N], PostMinion[N], PostDemon[N],
    ///     followed by PreScenes doubles and PostScenes doubles using the exact same scene layout!
    ///   Then, optionally, one trailing double: DayDemonShare (absent = 0).
    /// </summary>
    public static int RegisterCompiledFactor(int[] metaInts, double[] metaDoubles)
    {
        int iPos = 0;
        int dPos = 0;

        int n = metaInts[iPos++];
        int colFlags = metaInts[iPos++];   // bit 0: converted column; bit 1: Unrequited column
        bool hasConv = (colFlags & 1) != 0;
        bool hasUnreq = (colFlags & 2) != 0;
        int sceneCount = metaInts[iPos++];
        int splitCount = metaInts[iPos++];

        var factor = new CompiledMovementFactor
        {
            PeopleCount = n,
            HasConvertedProfiles = hasConv,
            TracePasserEps = metaDoubles[dPos++],
            TraceUnknownWeight = metaDoubles[dPos++],
            ProfGood = SliceDoubles(metaDoubles, ref dPos, n),
            ProfMinion = SliceDoubles(metaDoubles, ref dPos, n),
            ProfDemon = SliceDoubles(metaDoubles, ref dPos, n),
            ProfConverted = hasConv ? SliceDoubles(metaDoubles, ref dPos, n) : Array.Empty<double>(),
            ProfUnrequited = hasUnreq ? SliceDoubles(metaDoubles, ref dPos, n) : Array.Empty<double>(),
            SceneTables = new SceneTableData[sceneCount],
            ScionSplits = new ScionSplitData[splitCount],
        };

        // Read scene headers first or inline: reading scene headers inline with scene doubles keeps packing linear!
        for (int s = 0; s < sceneCount; s++)
        {
            factor.SceneTables[s] = ReadSceneTable(n, metaInts, ref iPos, metaDoubles, ref dPos);
        }

        for (int k = 0; k < splitCount; k++)
        {
            int execIdx = metaInts[iPos++];
            int aliveMask = metaInts[iPos++];
            int preScCount = metaInts[iPos++];
            int postScCount = metaInts[iPos++];

            var split = new ScionSplitData
            {
                ExecutedIdx = execIdx,
                AliveDemonMask = aliveMask,
                PreGood = SliceDoubles(metaDoubles, ref dPos, n),
                PreMinion = SliceDoubles(metaDoubles, ref dPos, n),
                PreDemon = SliceDoubles(metaDoubles, ref dPos, n),
                PostGood = SliceDoubles(metaDoubles, ref dPos, n),
                PostMinion = SliceDoubles(metaDoubles, ref dPos, n),
                PostDemon = SliceDoubles(metaDoubles, ref dPos, n),
                PreScenes = new SceneTableData[preScCount],
                PostScenes = new SceneTableData[postScCount],
            };
            for (int ps = 0; ps < preScCount; ps++)
            {
                split.PreScenes[ps] = ReadSceneTable(n, metaInts, ref iPos, metaDoubles, ref dPos);
            }
            for (int qs = 0; qs < postScCount; qs++)
            {
                split.PostScenes[qs] = ReadSceneTable(n, metaInts, ref iPos, metaDoubles, ref dPos);
            }
            factor.ScionSplits[k] = split;
        }

        // Optional trailing double: the day-killer share. Absent means 0, so old packings read the same.
        if (dPos < metaDoubles.Length)
        {
            factor.DayDemonShare = metaDoubles[dPos++];
        }
        // Optional trailing Hexer kills: ints [K, (places, aliveMask, regMask x places) x K],
        // doubles [floor, (n shares per place) ...]. Only written with a share above 0.
        if (iPos < metaInts.Length && dPos < metaDoubles.Length)
        {
            int k = metaInts[iPos++];
            factor.HexFloor = metaDoubles[dPos++];
            factor.HexKills = new HexKill[k];
            for (int i = 0; i < k; i++)
            {
                var hk = new HexKill();
                int places = metaInts[iPos++];
                hk.AliveMask = metaInts[iPos++];
                hk.Night = metaInts[iPos++];
                hk.RegMasks = new int[places];
                hk.Shares = new double[places][];
                for (int p = 0; p < places; p++)
                {
                    hk.RegMasks[p] = metaInts[iPos++];
                    var sh = new double[n];
                    for (int j = 0; j < n; j++)
                        sh[j] = metaDoubles[dPos++];
                    hk.Shares[p] = sh;
                }
                factor.HexKills[i] = hk;
            }
            // Then the possible successions: [S, (executed, exec day, alive mask) x S].
            if (iPos < metaInts.Length)
            {
                int sc = metaInts[iPos++];
                factor.HexSuccessions = new HexSuccession[sc];
                for (int i = 0; i < sc; i++)
                {
                    factor.HexSuccessions[i] = new HexSuccession
                    {
                        ExecutedIdx = metaInts[iPos++],
                        ExecDay = metaInts[iPos++],
                        AliveDemonMask = metaInts[iPos++],
                    };
                }
            }
        }

        return SolverContext.RegisterMovementFactor(factor);
    }

    /// <summary>
    /// Attaches the sighting contests to a registered factor.
    /// ints: [P, then per contest: person, k, sighter x k, then per sighter a converted flag].
    /// doubles: [truth, then per contest, per subset m = 1 .. 2^k - 1: good, minion, demon,
    /// converted, C; then per flagged sighter j, per subset m containing j: the same five].
    /// </summary>
    public static void AttachContests(int factorHandle, int[] ints, double[] doubles)
    {
        var factor = SolverContext.GetMovementFactor(factorHandle);
        if (factor == null)
            return;
        int iPos = 0;
        int dPos = 0;
        int count = ints[iPos++];
        factor.ContestTruth = doubles[dPos++];
        factor.Contests = new SightingContest?[factor.PeopleCount];
        for (int c = 0; c < count; c++)
        {
            int person = ints[iPos++];
            int k = ints[iPos++];
            var ct = new SightingContest { Sighters = new int[k] };
            for (int j = 0; j < k; j++)
                ct.Sighters[j] = ints[iPos++];
            int subsets = (1 << k) - 1;
            ct.Alt = new double[subsets][];
            ct.C = new double[subsets];
            for (int m = 0; m < subsets; m++)
            {
                ct.Alt[m] = SliceDoubles(doubles, ref dPos, 4);
                ct.C[m] = doubles[dPos++];
            }
            ct.ConvAlt = new double[k][][];
            ct.ConvC = new double[k][];
            for (int j = 0; j < k; j++)
            {
                if (ints[iPos++] == 0)
                    continue;
                ct.ConvAlt[j] = new double[subsets][];
                ct.ConvC[j] = new double[subsets];
                for (int m = 1; m <= subsets; m++)
                {
                    if ((m & (1 << j)) == 0)
                        continue;
                    ct.ConvAlt[j][m - 1] = SliceDoubles(doubles, ref dPos, 4);
                    ct.ConvC[j][m - 1] = doubles[dPos++];
                }
            }
            factor.Contests[person] = ct;
        }
    }

    /// <summary>
    /// Attaches the quiet-night Warden guards to a registered factor.
    /// ints: [K, then per guard: source, target, night]. doubles: [R x K, then per subset
    /// T = 1 .. 2^K - 1: the demon profile of each person; then, per Scion split in order,
    /// the same subsets for its before profiles and then for its after profiles].
    /// </summary>
    public static void AttachListMix(int factorHandle, int watcher, double broken, double altScale, bool toldCursed, int nextHandle, int altHandle)
    {
        AttachListMix(factorHandle, watcher, broken, altScale, toldCursed, nextHandle, altHandle, false, false);
    }

    /// <summary>AttachListMix for a Lamplighter's count: <paramref name="evilTakesAlt"/> and
    /// <paramref name="soundZero"/> (CompiledMovementFactor.ListMixEvilTakesAlt, ListMixSoundZero).</summary>
    public static void AttachListMix(int factorHandle, int watcher, double broken, double altScale, bool toldCursed, int nextHandle, int altHandle, bool evilTakesAlt, bool soundZero)
    {
        AttachListMix(factorHandle, watcher, broken, altScale, toldCursed, nextHandle, altHandle, evilTakesAlt, soundZero, 0);
    }

    /// <summary>AttachListMix with the omen claimants whose window covers the list or count
    /// (CompiledMovementFactor.ListMixOmenMask).</summary>
    public static void AttachListMix(int factorHandle, int watcher, double broken, double altScale, bool toldCursed, int nextHandle, int altHandle, bool evilTakesAlt, bool soundZero, int omenMask, int passers = 0)
    {
        var factor = SolverContext.GetMovementFactor(factorHandle);
        if (factor == null)
            return;
        factor.ListMixPassers = passers;
        factor.ListMixOmenMask = omenMask;
        factor.ListMixToldCursed = toldCursed;
        factor.ListMixEvilTakesAlt = evilTakesAlt;
        factor.ListMixSoundZero = soundZero;
        factor.ListMixWatcher = watcher;
        factor.ListMixBroken = broken;
        factor.ListMixNext = SolverContext.GetMovementFactor(nextHandle);
        factor.ListMixAlt = SolverContext.GetMovementFactor(altHandle);
        factor.ListMixAltScale = altScale;
        SetListNorm(factor.ListMixAlt, factor);
    }

    /// <summary>Score <paramref name="f"/> and everything under it on <paramref name="src"/>'s
    /// scale: the same divisors in BaseScore, the direct profiles and each succession
    /// split's.</summary>
    private static void SetListNorm(CompiledMovementFactor? f, CompiledMovementFactor? src)
    {
        if (f == null || src == null)
            return;
        f.NormGood = src.NormGood ?? src.ProfGood;
        if (f.ScionSplits.Length == src.ScionSplits.Length)
        {
            for (int k = 0; k < f.ScionSplits.Length; k++)
            {
                f.ScionSplits[k].NormPreGood = src.ScionSplits[k].NormPreGood ?? src.ScionSplits[k].PreGood;
                f.ScionSplits[k].NormPostGood = src.ScionSplits[k].NormPostGood ?? src.ScionSplits[k].PostGood;
            }
        }
        SetListNorm(f.ListMixNext, src);
        SetListNorm(f.ListMixAlt, src);
        SetListNorm(f.Dark?.Next, src);
        SetListNorm(f.Dark?.Alt, src);
    }

    /// <summary>ints: [heirs, H, hanged x H]. doubles: [type share, the Marked's chance].</summary>
    public static void AttachDarkMix(int factorHandle, int nextHandle, int altHandle, int[] ints, double[] doubles)
    {
        var factor = SolverContext.GetMovementFactor(factorHandle);
        if (factor == null)
            return;
        int h = ints[1];
        var dark = new DarkMixData
        {
            Next = SolverContext.GetMovementFactor(nextHandle),
            Alt = SolverContext.GetMovementFactor(altHandle),
            Heirs = ints[0],
            Hanged = ints.AsSpan(2, h).ToArray(),
            TypeShare = doubles[0],
            MarkedChance = doubles[1],
        };
        factor.Dark = dark;
        SetListNorm(dark.Alt, factor);
    }

    /// <summary>The chance that night was dark in this world: certain where a Minion was hanged, the usual rate where a
    /// Marked soul was. Someone the Revenant turned is no Minion, and the Demon's own hanging doesn't bring it.</summary>
    private static double DarkChance(WorldEntry world, DarkMixData dark)
    {
        double ordinary = 1.0;
        int demon = world.DemonOrMinusOne;
        foreach (int who in dark.Hanged)
        {
            int bit = 1 << who;
            if ((world.Evil & bit) != 0)
            {
                if (who != demon)
                    ordinary *= demon >= 0 && (dark.Heirs & (1 << demon)) != 0 ? 0.5 : 0.0;
            }
            else if (world.Marked == who)
            {
                ordinary *= 1.0 - dark.MarkedChance;
            }
        }
        return 1.0 - ordinary;
    }

    private static double ScoreDark(WorldEntry world, DarkMixData dark)
    {
        if (dark.TypeShare > 0.0)
            return (1.0 - dark.TypeShare) * ScoreMixed(world, dark.Next) + dark.TypeShare * ScoreMixed(world, dark.Alt);
        double p = DarkChance(world, dark);
        if (p <= 0.0)
            return ScoreMixed(world, dark.Next);
        double next = p < 1.0 ? ScoreMixed(world, dark.Next) : 0.0;
        return (1.0 - p) * next + p * ScoreMixed(world, dark.Alt);
    }

    /// <summary>ints: [kinds, barred, B, per bell (night, source, relay, told cursed, passers, omen claimants), n ends, then per bell state (0 none,
    /// then each bell): the hunter's factor handle or -1, then n Demon-home handles or -1; S, per scene (night, has a third
    /// trace); R, per reading (is a role, source, relay, passers, omen claimants, night, mask, can hunt, told cursed | names it * 2); then the nights the Maniac and the Demon are
    /// known to have hunted].
    /// doubles: [extra trace chance, a broken chance per bell, n weights per third trace, then a broken chance per reading, how far a misfit is allowed for].</summary>
    public static void AttachManiac(int factorHandle, int[] ints, double[] doubles)
    {
        var factor = SolverContext.GetMovementFactor(factorHandle);
        if (factor == null)
            return;
        int n = factor.PeopleCount;
        int i = 0;
        int d = 0;
        var mz = new ManiacData { Kinds = ints[i++], Barred = ints[i++], ExtraTrace = doubles[d++] };
        mz.Bells = new ManiacBell[ints[i++]];
        for (int b = 0; b < mz.Bells.Length; b++)
            mz.Bells[b] = new ManiacBell
            {
                Night = ints[i++],
                By = new ManiacTeller { Source = ints[i++], Relay = ints[i++], ToldCursed = ints[i++] != 0, Passers = ints[i++], OmenMask = ints[i++] },
                Broken = doubles[d++],
            };
        mz.Ends = ints.AsSpan(i, n).ToArray();
        i += n;
        mz.HuntMasks = new int[mz.Bells.Length + 1][];
        for (int b = 0; b <= mz.Bells.Length; b++)
        {
            int bellIdx = b - 1;
            mz.HuntMasks[b] = new int[n];
            for (int m = 0; m < n; m++)
            {
                int mask = 0;
                for (int night = 1; night < 31; night++)
                {
                    if (Hunts(mz, m, bellIdx, night))
                        mask |= 1 << night;
                }
                mz.HuntMasks[b][m] = mask;
            }
        }
        mz.DemonHome = new CompiledMovementFactor?[mz.Bells.Length + 1][];
        mz.Hunter = new CompiledMovementFactor?[mz.Bells.Length + 1];
        CompiledMovementFactor? At(int h) => h < 0 ? null : SolverContext.GetMovementFactor(h);
        for (int b = 0; b <= mz.Bells.Length; b++)
        {
            mz.Hunter[b] = At(ints[i++]);
            mz.DemonHome[b] = new CompiledMovementFactor?[n];
            for (int p = 0; p < n; p++)
                mz.DemonHome[b][p] = At(ints[i++]);
        }
        int scenes = ints[i++];
        mz.SceneNights = new int[scenes];
        mz.W3 = new double[scenes][];
        for (int s = 0; s < scenes; s++)
        {
            mz.SceneNights[s] = ints[i++];
            mz.W3[s] = ints[i++] != 0 ? SliceDoubles(doubles, ref d, n) : Array.Empty<double>();
        }
        mz.Readings = new ManiacReading[ints[i++]];
        for (int r = 0; r < mz.Readings.Length; r++)
        {
            var rd = new ManiacReading { IsRole = ints[i++] != 0 };
            rd.By = new ManiacTeller { Source = ints[i++], Relay = ints[i++], Passers = ints[i++], OmenMask = ints[i++] };
            rd.Night = ints[i++];
            rd.Mask = ints[i++];
            rd.CanHunt = ints[i++];
            int flags = ints[i++];
            rd.By.ToldCursed = (flags & 1) != 0;
            rd.NamesManiac = (flags & 2) != 0;
            rd.Killer = (flags & 4) != 0;
            rd.Broken = doubles[d++];
            mz.Readings[r] = rd;
        }
        mz.ManiacHunted = ints[i++];
        mz.DemonHunted = ints[i++];
        mz.Misfit = doubles[d++];
        factor.Maniac = mz;
    }

    /// <summary>The world weighed over who did the killing: the Demon, or each Minion in turn as the Maniac. `dayType`: the Demon is a
    /// Hexer, whose hex kills only on the nights no Maniac hunts.
    /// Good bystanders (and unchanged Minions, plus the Demon when reused) are evaluated once per world
    /// and shared across DirectScore and every (m, bell) HunterScore branch without divisions.</summary>
    private static double ManiacScore(WorldEntry world, CompiledMovementFactor factor, bool dayType = false)
    {
        var mz = factor.Maniac;
        if (mz == null)
            return DirectScore(world, factor, dayType);
        int demon = world.DemonOrMinusOne;
        int evil = world.Evil;
        int conv = world.ConvertedOrMinusOne;
        int minions = evil & ~(1 << demon);
        double each = 1.0 / RoleConstraintsKernel.KindsLeft(minions, mz.Barred, mz.Kinds);
        double none = Math.Max(0.0, 1.0 - each * BitOperations.PopCount((uint)(minions & ~mz.Barred)));
        double total = 0.0;
        // Whose the killings were is a public fact, counted once for the whole town (Maniac.hanged_odds), so what it says of this town is
        // divided out here. It knows of no bell: what a believed one changes is this evidence's own, and stays (review of #1478).
        bool known = (mz.ManiacHunted | mz.DemonHunted) != 0;
        double fitted = 0.0;
        if (known && mz.ManiacHunted != 0)
            none *= mz.Misfit;
        if (known)
            fitted = none;

        bool sharedReady = false;
        double goodProd = 1.0;
        double demonDirectFactor = 1.0;
        bool hasDemonDirect = false;
        double demonHexFactor = 1.0;
        int unreq = -1;
        double[] divisor = factor.NormGood ?? factor.ProfGood;
        int n = factor.PeopleCount;
        Span<double> minionBase = n <= 32 ? stackalloc double[n] : new double[n];

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        double PersonFactor(int i, bool hunts, CompiledMovementFactor from, bool pDayType)
        {
            double pVal = PersonValue(i, evil, conv, demon, hunts, factor.HasConvertedProfiles,
                from.ProfGood, from.ProfMinion, from.ProfDemon, from.ProfConverted,
                from.Contests, factor.Contests, factor.ContestTruth, pDayType,
                from.Guards, unreq, factor.ProfUnrequited);
            return Math.Max(pVal, GdFloor1e30) / Math.Max(divisor[i], GdFloor1e30);
        }

        void EnsureShared(Span<double> minionBaseOut)
        {
            if (sharedReady)
                return;
            sharedReady = true;
            unreq = UnrequitedHolder(world, factor);
            for (int i = 0; i < n; i++)
            {
                if ((evil & (1 << i)) == 0 && i != demon)
                    goodProd *= PersonFactor(i, false, factor, dayType);
            }
            for (int left = minions; left != 0; left &= left - 1)
            {
                int j = BitOperations.TrailingZeroCount((uint)left);
                minionBaseOut[j] = PersonFactor(j, false, factor, dayType);
            }
            if (dayType && demon >= 0)
                demonHexFactor = PersonFactor(demon, false, factor, true);
        }

        if (none > 0.0)
        {
            double direct = ManiacReadings(world, mz, -1, -1);
            // Three traces take a killer who leaves two: never the Demon alone.
            for (int s = 0; s < factor.SceneTables.Length && direct > 0.0; s++)
            {
                if (factor.SceneTables[s].SceneTraceCount > 2)
                    direct = 0.0;
            }
            if (direct > 0.0)
            {
                EnsureShared(minionBase);
                double directScore = goodProd;
                for (int left = minions; left != 0; left &= left - 1)
                {
                    int j = BitOperations.TrailingZeroCount((uint)left);
                    directScore *= minionBase[j];
                }
                if (demon >= 0)
                {
                    if (dayType)
                    {
                        directScore *= demonHexFactor;
                    }
                    else
                    {
                        demonDirectFactor = PersonFactor(demon, true, factor, false);
                        hasDemonDirect = true;
                        directScore *= demonDirectFactor;
                    }
                }
                directScore *= SceneScore(evil, conv, demon, factor.SceneTables, factor.TracePasserEps, factor.TraceUnknownWeight);
                directScore *= MonitorScoreWorld(world, factor.MonitorTables, dayType, -1, 0, -1);
                total = none * direct * directScore * (dayType ? HexFactor(world, factor) : 1.0);
            }
        }
        int bell = -1;
        for (int b = 0; b < mz.Bells.Length && bell < 0; b++)
        {
            if (Sound(world, mz.Bells[b].By, false))
                bell = b;
        }
        for (int left = minions; left != 0; left &= left - 1)
        {
            int m = BitOperations.TrailingZeroCount((uint)left);
            if ((mz.Barred & (1 << m)) != 0)
                continue;
            // A poisoned Sexton rang it and stopped nobody, and still tells of it: the Maniac hunted that night too.
            double failed = bell >= 0 ? mz.Bells[bell].Broken : 1.0;
            double fits = 1.0;
            if (known)
                fitted += each * FitsHunts(mz, m, -1);
            for (int k = 0; k < 2; k++)
            {
                double part = k == 0 ? 1.0 - failed : failed;
                if (known)
                    fits = FitsHunts(mz, m, k == 0 ? bell : -1);
                double read = part > 0.0 ? ManiacReadings(world, mz, m, k == 0 ? bell : -1) : 0.0;
                if (read > 0.0)
                {
                    EnsureShared(minionBase);
                    double otherMinionsProd = 1.0;
                    for (int o = minions; o != 0; o &= o - 1)
                    {
                        int j = BitOperations.TrailingZeroCount((uint)o);
                        if (j != m)
                            otherMinionsProd *= minionBase[j];
                    }
                    int activeBell = k == 0 ? bell : -1;
                    var asDemon = mz.DemonHome[activeBell + 1][m] ?? factor;
                    var asHunter = mz.Hunter[activeBell + 1] ?? factor;
                    double hunterFactor = PersonFactor(m, true, asHunter, false);
                    double demonFactor = 1.0;
                    if (demon >= 0)
                    {
                        if (dayType)
                        {
                            demonFactor = demonHexFactor;
                        }
                        else if (asDemon == factor && hasDemonDirect)
                        {
                            demonFactor = demonDirectFactor;
                        }
                        else
                        {
                            demonFactor = PersonFactor(demon, true, asDemon, false);
                            if (asDemon == factor)
                            {
                                demonDirectFactor = demonFactor;
                                hasDemonDirect = true;
                            }
                        }
                    }
                    total += each * part * fits * read * HunterScore(world, factor, m, activeBell, dayType,
                        goodProd * otherMinionsProd * hunterFactor * demonFactor);
                }
            }
        }
        return known && fitted > 0.0 ? total / fitted : total;
    }

    /// <summary>How well this Maniac fits whose killings they were (as Maniac.fits_hunts, but a rung bell gives its night to the
    /// Demon). Nobody was the Maniac if the Demon hunted on the first night.</summary>
    private static double FitsHunts(ManiacData mz, int m, int bell)
    {
        int hunts = mz.HuntMasks[bell + 1][m];
        return (mz.ManiacHunted & ~hunts) != 0 || (mz.DemonHunted & (hunts | 1)) != 0 ? mz.Misfit : 1.0;
    }

    /// <summary>Whether a reading says anything in this world: nobody who could have made it up is evil (its reader, the Medium
    /// who relayed it, or everyone who passed it on), nor was the gift broken for the whole case or by an omen.
    /// `exempt`: a gift that doesn't break (a Veteran's).</summary>
    private static bool Sound(WorldEntry world, in ManiacTeller by, bool exempt)
    {
        bool Bad(int who) => who >= 0 && (world.Evil & (1 << who)) != 0;
        bool Deluded(int who) => who >= 0 && world.EffectiveModifier == WorldEntry.ModDelusional && (world.Holders & (1 << who)) != 0;
        int teller = by.Relay >= 0 ? by.Relay : by.Source;
        if (Bad(by.Source) || Bad(by.Relay) || (by.ToldCursed && teller >= 0 && world.ConvertedOrMinusOne == teller)
            || RoleConstraintsKernel.PassersEvil(by.Passers, world.Evil, world.ConvertedOrMinusOne) || Deluded(by.Relay))
            return false;
        return exempt || !(Deluded(by.Source)
            || (by.OmenMask != 0 && world.EffectiveModifier == WorldEntry.ModIllOmened && (world.Holders & by.OmenMask) != 0));
    }

    private static bool Hunts(ManiacData mz, int m, int bell, int night) =>
        m >= 0 && night > 0 && night < mz.Ends[m] && !(bell >= 0 && mz.Bells[bell].Night == night);

    /// <summary>How much likelier the readings are with this Maniac (-1: none) than over everyone it could be, which
    /// RoleConstraints has already counted.</summary>
    private static double ManiacReadings(WorldEntry world, ManiacData mz, int m, int bell)
    {
        double result = 1.0;
        int demon = world.DemonOrMinusOne;
        int minions = world.Evil & ~(1 << demon);
        for (int r = 0; r < mz.Readings.Length; r++)
        {
            var it = mz.Readings[r];
            if (!Sound(world, it.By, !it.IsRole && !it.Killer))
                continue;
            if (it.Killer)
            {
                // A Coroner's list says which of the two came for someone that night.
                result *= Hunts(mz, m, bell, it.Night) == it.NamesManiac ? 1.0 : it.Broken;
                continue;
            }
            if (it.IsRole)
            {
                if ((minions & it.Mask) == 0)
                    continue;
                bool isIt = m >= 0 && it.Mask == 1 << m;
                double kinds = RoleConstraintsKernel.KindsLeft(minions, mz.Barred, mz.Kinds);
                double fits = it.NamesManiac == isIt ? (isIt ? kinds : kinds / Math.Max(kinds - 1.0, 1.0)) : 0.0;
                result *= (1.0 - it.Broken) * fits + it.Broken;
                continue;
            }
            double could = RoleConstraintsKernel.HunterFrom(demon, minions, it.Mask, it.CanHunt, mz.Barred, mz.Kinds);
            // Where nobody could have come from there, a good teller's gift was broken, which the role check weighs.
            if (could <= 0.0)
                continue;
            int hunter = Hunts(mz, m, bell, it.Night) ? m : demon;
            result *= (1.0 - it.Broken) * ((it.Mask & (1 << hunter)) != 0 ? 1.0 / could : 0.0) + it.Broken;
        }
        return result;
    }

    /// <summary>The evidence with this Minion as the Maniac: they walk to each victim's door until they're hanged, and
    /// the Demon keeps home until then. A Hexer never walks to a door: it's out as any Minion might be, and its hex kills on
    /// the nights the Maniac doesn't. `personProduct` is the precomputed product of all per-person factors for this
    /// (m, bell) branch from ManiacScore.</summary>
    private static double HunterScore(WorldEntry world, CompiledMovementFactor factor, int m, int bell, bool dayType, double personProduct)
    {
        var mz = factor.Maniac;
        if (mz == null)
            return 0.0;
        int demon = world.DemonOrMinusOne;
        double result = (dayType ? HexFactor(world, factor, -1, 0, m, bell) : 1.0) * personProduct;
        for (int s = 0; s < factor.SceneTables.Length; s++)
        {
            var st = factor.SceneTables[s];
            result *= Hunts(mz, m, bell, mz.SceneNights[s])
                ? ManiacScene(world, factor, st, mz.W3[s], m, dayType ? -1 : demon)
                : (st.SceneTraceCount > 2 ? 0.0 : SceneOne(world.Evil, world.ConvertedOrMinusOne, demon, st, factor.TracePasserEps, factor.TraceUnknownWeight));
            if (result <= 0.0)
                return 0.0;
        }
        return result * MonitorScoreWorld(world, factor.MonitorTables, dayType, -1, 0, m, bell, mz);
    }

    /// <summary>A scene where the Maniac left two traces: one alone was never theirs, and a third is a passer's. Every way
    /// of telling theirs apart is as likely. How many there are counts too, against how often the Demon's own scene
    /// shows as many (its second is always a passer's). `home`: the Demon, who kept in, or -1 for a Hexer, who may have passed by.</summary>
    private static double ManiacScene(WorldEntry world, CompiledMovementFactor factor, SceneTableData st, double[] w3, int m, int home)
    {
        var mz = factor.Maniac;
        if (mz == null || st.SceneTraceCount < 2)
            return 0.0;
        int evil = world.Evil;
        int conv = world.ConvertedOrMinusOne;
        int demon = world.DemonOrMinusOne;
        double eps = factor.TracePasserEps;
        double w1 = st.W1[m];
        if (st.SceneTraceCount == 2)
        {
            double own = st.TwoCited ? w1 * st.W2[m] : w1;
            double demonShows = mz.ExtraTrace * PasserChance(evil, conv, demon, -1, st, eps);
            double alone = 1.0 - mz.ExtraTrace * PasserChance(evil, conv, m, home, st, eps);
            return own * alone / Math.Max(demonShows, 1e-12);
        }
        double p1 = PasserExpectedWeight(evil, conv, m, st, st.W1, eps, factor.TraceUnknownWeight, home);
        if (!st.TwoCited)
            return (2.0 * w1 + p1) / 3.0;
        double w2 = st.W2[m];
        double p2 = PasserExpectedWeight(evil, conv, m, st, st.W2, eps, factor.TraceUnknownWeight, home);
        if (w3.Length == 0)
            return (w1 * w2 + w1 * p2 + p1 * w2) / 3.0;
        double p3 = PasserExpectedWeight(evil, conv, m, st, w3, eps, factor.TraceUnknownWeight, home);
        return (w1 * w2 * p3 + w1 * p2 * w3[m] + p1 * w2 * w3[m]) / 3.0;
    }

    /// <summary>The chance anyone but the killer passed that door (and `home`, who kept in).</summary>
    private static double PasserChance(int evilMask, int convIdx, int killer, int home, SceneTableData st, double eps)
    {
        double nobody = 1.0 - eps;
        for (int j = 0; j < st.CrossGood.Length; j++)
        {
            if (j == killer || j == home || j == st.VictimIdx)
                continue;
            nobody *= 1.0 - Math.Clamp(CrossOf(st, j, evilMask, convIdx), 0.0, 1.0);
        }
        return 1.0 - nobody;
    }

    private static double CrossOf(SceneTableData st, int j, int evilMask, int convIdx) =>
        convIdx == j && st.CrossConverted.Length == st.CrossGood.Length ? st.CrossConverted[j]
            : ((evilMask & (1 << j)) != 0 ? st.CrossMinion[j] : st.CrossGood[j]);

    public static void AttachMonitorTables(int factorHandle, int[] ints, double[] doubles)
    {
        var factor = SolverContext.GetMovementFactor(factorHandle);
        if (factor == null || ints.Length == 0)
            return;
        int n = factor.PeopleCount;
        int count = ints[0];
        if (count <= 0)
        {
            factor.MonitorTables = Array.Empty<MonitorTableData>();
            return;
        }
        var tables = new MonitorTableData[count];
        int iPos = 1;
        int dPos = 0;
        for (int t = 0; t < count; t++)
        {
            int srcIdx = ints[iPos++];
            int night = ints[iPos++];
            int roleKind = ints[iPos++];
            int targetGoodIdx = ints[iPos++];
            int monitorGoodIdx = ints[iPos++];
            int townCount = ints[iPos++];
            int minionCount = ints[iPos++];
            int demonCount = ints[iPos++];
            int declaredDemonCount = ints[iPos++];
            int omenMask = ints[iPos++];
            int flags = ints[iPos++]; // bit0 toldCursed, bit1 nightCursed, bit2 hasConverted, bit3 demonRoleMatchesActual
            bool toldCursed = (flags & 1) != 0;
            bool nightCursed = (flags & 2) != 0;
            bool hasConv = (flags & 4) != 0;
            bool demonRoleMatchesActual = (flags & 8) != 0;
            bool nobody = (flags & 16) != 0;
            bool namesManiac = (flags & 32) != 0;
            int passers = ints[iPos++];

            var claimed = new int[n];
            for (int p = 0; p < n; p++)
                claimed[p] = ints[iPos++];

            double brokenChance = doubles[dPos++];
            double hearingWeight = doubles[dPos++];
            double markedEvilChance = doubles[dPos++];
            double[] cGood = SliceDoubles(doubles, ref dPos, n);
            double[] cMinion = SliceDoubles(doubles, ref dPos, n);
            double[] cDemon = SliceDoubles(doubles, ref dPos, n);
            double[] cConv = hasConv ? SliceDoubles(doubles, ref dPos, n) : Array.Empty<double>();

            tables[t] = new MonitorTableData
            {
                SourceIdx = srcIdx,
                Night = night,
                RoleKind = roleKind,
                TargetGoodIdx = targetGoodIdx,
                MonitorGoodIdx = monitorGoodIdx,
                TownCount = townCount,
                MinionCount = minionCount,
                DemonCount = demonCount,
                DeclaredDemonCount = declaredDemonCount,
                OmenMask = omenMask,
                ToldCursed = toldCursed,
                NightCursed = nightCursed,
                DemonRoleMatchesActual = demonRoleMatchesActual,
                Nobody = nobody,
                NamesManiac = namesManiac,
                Passers = passers,
                BrokenChance = brokenChance,
                HearingWeight = hearingWeight,
                MarkedEvilChance = markedEvilChance,
                ClaimedGoodIdx = claimed,
                CrossGood = cGood,
                CrossMinion = cMinion,
                CrossDemon = cDemon,
                CrossConverted = cConv,
            };
        }
        // Optional trailing Scion split execution days (one per split) so SplitScore uses the
        // executed Demon before ExecDay and the successor from ExecDay on.
        for (int s = 0; s < factor.ScionSplits.Length && iPos < ints.Length; s++)
            factor.ScionSplits[s].ExecDay = ints[iPos++];
        factor.MonitorTables = tables;
    }

    /// <summary>
    /// Exact probability that an honest, sound Monitor reports "a R walked" in <paramref name="world"/>,
    /// together with P("nobody walked") = prod_{p != src} (1 - c[p]):
    ///   P_walk(R) = sum_{p != src} c[p] * E[1 / (1 + K_{-p})] * match(p, R | world),
    /// where K_{-p} is the Poisson-binomial count of other crossers on the block.
    /// Summing P_walk(R) over every script role R plus P_nobody equals 1 identically.
    /// </summary>
    internal static (double pWalk, double pNobody) MonitorWalkedAndNobodyProb(
        MonitorTableData mt, WorldEntry world, bool dayType, int demonOverride = -1, int maniac = -2, bool maniacHunts = false)
    {
        int n = mt.CrossGood.Length;
        int src = mt.SourceIdx;
        if (n <= 1)
            return (0.0, 1.0);

        Span<double> c = stackalloc double[n];
        int evil = world.Evil;
        int demon = demonOverride >= 0 ? demonOverride : world.DemonOrMinusOne;
        int conv = world.ConvertedOrMinusOne;
        int marked = world.Marked;

        double pNobody = 1.0;
        for (int p = 0; p < n; p++)
        {
            if (p == src)
            {
                c[p] = 0.0;
                continue;
            }
            if (p == conv && mt.CrossConverted.Length > p)
                c[p] = mt.CrossConverted[p];
            else if (p == demon)
                c[p] = dayType ? mt.CrossMinion[p] : (maniacHunts ? 0.0 : mt.CrossDemon[p]);
            else if (maniacHunts && p == maniac)
                c[p] = mt.CrossDemon[p];
            else if ((evil & (1 << p)) != 0)
                c[p] = mt.CrossMinion[p];
            else
                c[p] = mt.CrossGood[p];
            if (c[p] < 0.0) c[p] = 0.0;
            else if (c[p] > 1.0) c[p] = 1.0;
            pNobody *= 1.0 - c[p];
        }

        // Good roles already accounted for by good people in this world (plus monitor for src).
        long usedGoodMask = 0L;
        if (mt.MonitorGoodIdx >= 0 && mt.MonitorGoodIdx < 63)
            usedGoodMask |= 1L << mt.MonitorGoodIdx;
        for (int p = 0; p < n; p++)
        {
            if (p == src || (evil & (1 << p)) != 0)
                continue;
            int cg = mt.ClaimedGoodIdx[p];
            if (cg >= 0 && cg < 63)
                usedGoodMask |= 1L << cg;
        }
        int usedGoodCount = BitOperations.PopCount((ulong)usedGoodMask);
        int unclaimedGoodCount = mt.TownCount - usedGoodCount;
        int evilRoleCount = mt.DemonCount + mt.MinionCount;

        // Exact E[1 / (1 + K_{-p})] via Poisson-binomial DP for each crosser p with c[p] > 0.
        Span<double> dp = stackalloc double[n];
        double total = 0.0;
        for (int p = 0; p < n; p++)
        {
            if (p == src || c[p] <= 0.0)
                continue;

            bool isOrigEvil = (evil & (1 << p)) != 0;
            bool isDemon = p == demon;
            bool isConvTonight = p == conv && mt.NightCursed;
            bool isMarked = p == marked && !isOrigEvil && !isConvTonight;

            double match = 0.0;
            if (isDemon)
            {
                if (mt.RoleKind == 2 && mt.DemonRoleMatchesActual && mt.DeclaredDemonCount > 0)
                    match = 1.0 / mt.DeclaredDemonCount;
            }
            else if (isOrigEvil)
            {
                if (mt.RoleKind == 1 && mt.MinionCount > 0)
                    match = maniac == -2 ? 1.0 / mt.MinionCount
                        : (p == maniac ? (mt.NamesManiac ? 1.0 : 0.0) : (mt.NamesManiac ? 0.0 : 1.0 / Math.Max(mt.MinionCount - 1, 1)));
            }
            else
            {
                double goodProb = 0.0;
                if (mt.RoleKind == 0 && mt.TargetGoodIdx >= 0)
                {
                    int cg = mt.ClaimedGoodIdx[p];
                    if (cg >= 0)
                    {
                        goodProb = cg == mt.TargetGoodIdx ? 1.0 : 0.0;
                    }
                    else if (unclaimedGoodCount > 0)
                    {
                        goodProb = (mt.TargetGoodIdx < 63 && (usedGoodMask & (1L << mt.TargetGoodIdx)) != 0)
                            ? 0.0
                            : 1.0 / unclaimedGoodCount;
                    }
                    else if (mt.TownCount > 0)
                    {
                        goodProb = 1.0 / mt.TownCount;
                    }
                }
                if (isMarked)
                {
                    if ((mt.RoleKind == 1 || mt.RoleKind == 2) && evilRoleCount > 0)
                        match = mt.MarkedEvilChance / evilRoleCount;
                    else if (mt.RoleKind == 0)
                        match = (1.0 - mt.MarkedEvilChance) * goodProb;
                }
                else
                {
                    match = goodProb;
                }
            }

            if (match <= 0.0)
                continue;

            dp.Clear();
            dp[0] = 1.0;
            int maxK = 0;
            for (int j = 0; j < n; j++)
            {
                if (j == src || j == p)
                    continue;
                double cj = c[j];
                if (cj <= 0.0)
                    continue;
                double omc = 1.0 - cj;
                maxK++;
                for (int k = maxK; k >= 1; k--)
                    dp[k] = dp[k] * omc + dp[k - 1] * cj;
                dp[0] *= omc;
            }
            double invExp = 0.0;
            for (int k = 0; k <= maxK; k++)
                invExp += dp[k] / (1.0 + k);

            total += c[p] * invExp * match;
        }
        return (total, pNobody);
    }

    internal static double MonitorWalkedProb(MonitorTableData mt, WorldEntry world, bool dayType, int demonOverride = -1) =>
        MonitorWalkedAndNobodyProb(mt, world, dayType, demonOverride).pWalk;

    internal static double MonitorScoreWorld(
        WorldEntry world, MonitorTableData[] tables, bool dayType,
        int priorDemon = -1, int priorUntil = 0, int maniac = -2, int bell = -1, ManiacData? mz = null)
    {
        if (tables.Length == 0)
            return 1.0;
        double prod = 1.0;
        for (int t = 0; t < tables.Length; t++)
        {
            var mt = tables[t];
            int src = mt.SourceIdx;
            if (src < 0)
                continue;
            bool evilTeller = (world.Evil & (1 << src)) != 0
                || (mt.ToldCursed && world.ConvertedOrMinusOne == src)
                || RoleConstraintsKernel.PassersEvil(mt.Passers, world.Evil, world.ConvertedOrMinusOne);
            if (evilTeller)
                continue;

            int scriptRoles = mt.TownCount + mt.MinionCount + mt.DemonCount;
            if (scriptRoles <= 0)
                continue;
            int demonOverride = (priorDemon >= 0 && mt.Night < priorUntil) ? priorDemon : -1;
            var (pWalk, pNobody) = MonitorWalkedAndNobodyProb(mt, world, dayType, demonOverride, maniac, mz != null && Hunts(mz, maniac, bell, mt.Night));
            // Evil/broken baseline for naming a specific role: q = MonitorBrokenWalkedChance / S.
            // A broken Monitor says anything plausible, as a broken Dowser does (Michael, Nov 30:
            // not the sim's exact pattern of mistakes), so its branch is neutral.
            double q = MonitorBrokenWalkedChance / scriptRoles;
            // "No one walked" (A8, Michael, Dec 7): an evil or broken Monitor says it the rest of
            // the time (1 - MonitorBrokenWalkedChance), so an honest one's is weighed by pNobody
            // over that.
            double pSaid = pWalk;
            if (mt.Nobody)
            {
                pSaid = pNobody;
                q = 1.0 - MonitorBrokenWalkedChance;
            }
            double brokenRatio = 1.0;

            bool delusionalTeller = world.Marked != src
                && world.EffectiveModifier == WorldEntry.ModDelusional
                && (world.Holders & (1 << src)) != 0;
            bool omenPoisoned = mt.OmenMask != 0
                && world.EffectiveModifier == WorldEntry.ModIllOmened
                && (world.Holders & mt.OmenMask) != 0;

            double rawRatio;
            if (delusionalTeller || omenPoisoned)
            {
                rawRatio = brokenRatio;
            }
            else
            {
                double b = mt.BrokenChance;
                rawRatio = (1.0 - b) * (pSaid / q) + b * brokenRatio;
            }
            double ratio = mt.HearingWeight * rawRatio + (1.0 - mt.HearingWeight);
            prod *= Math.Max(ratio, GdFloor1e30);
        }
        return prod;
    }

    /// <summary>Direct entry points for GD/C# parity tests on a single attached Monitor table.</summary>
    public static double MonitorWalkedProbForTest(long packedWorld, int factorHandle, int tableIdx, bool dayType)
    {
        var factor = SolverContext.GetMovementFactor(factorHandle);
        if (factor == null || tableIdx < 0 || tableIdx >= factor.MonitorTables.Length)
            return 0.0;
        return MonitorWalkedProb(factor.MonitorTables[tableIdx], new WorldEntry(packedWorld), dayType);
    }

    public static double MonitorWalkedScoreForTest(long packedWorld, int factorHandle, bool dayType)
    {
        var factor = SolverContext.GetMovementFactor(factorHandle);
        if (factor == null || factor.MonitorTables.Length == 0)
            return 1.0;
        return MonitorScoreWorld(new WorldEntry(packedWorld), factor.MonitorTables, dayType);
    }

    /// <summary>Collects bitmask of people whose Marked status is read by MonitorTables in a factor tree.</summary>
    internal static int MonitorMarkedMask(CompiledMovementFactor? factor)
    {
        if (factor == null)
            return 0;
        int mask = 0;
        for (int t = 0; t < factor.MonitorTables.Length; t++)
        {
            var mt = factor.MonitorTables[t];
            for (int p = 0; p < mt.CrossGood.Length; p++)
            {
                if (p != mt.SourceIdx && mt.CrossGood[p] > 0.0)
                    mask |= 1 << p;
            }
        }
        if (factor.ListMixWatcher >= 0)
        {
            mask |= MonitorMarkedMask(factor.ListMixNext);
            mask |= MonitorMarkedMask(factor.ListMixAlt);
        }
        if (factor.Dark != null)
        {
            foreach (int who in factor.Dark.Hanged)
                mask |= 1 << who;
            mask |= MonitorMarkedMask(factor.Dark.Next);
            mask |= MonitorMarkedMask(factor.Dark.Alt);
        }
        return mask;
    }

    public static void AttachGuards(int factorHandle, int[] ints, double[] doubles)
    {
        var factor = SolverContext.GetMovementFactor(factorHandle);
        if (factor == null)
            return;
        int k = ints[0];
        var g = new GuardSet { Sources = new int[k], Targets = new int[k], Nights = new int[k], R = new double[k] };
        for (int j = 0; j < k; j++)
        {
            g.Sources[j] = ints[1 + 3 * j];
            g.Targets[j] = ints[2 + 3 * j];
            g.Nights[j] = ints[3 + 3 * j];
            g.R[j] = doubles[j];
        }
        int iPos = 1 + 3 * k;
        if (iPos + 2 < ints.Length)
        {
            g.HasCurse = ints[iPos] != 0;
            g.CurseFrom = ints[iPos + 1];
            g.CurseUntil = ints[iPos + 2];
        }
        int dPos = k;
        int subsets = (1 << k) - 1;
        g.AltDemon = ReadAlt(doubles, ref dPos, subsets, factor.PeopleCount);
        factor.Guards = k > 0 ? g : null;
        if (k == 0)
            return;
        foreach (var split in factor.ScionSplits)
        {
            split.PreGuards = new GuardSet { Sources = g.Sources, Targets = g.Targets, Nights = g.Nights, R = g.R, HasCurse = g.HasCurse, CurseFrom = g.CurseFrom, CurseUntil = g.CurseUntil, AltDemon = ReadAlt(doubles, ref dPos, subsets, factor.PeopleCount) };
            split.PostGuards = new GuardSet { Sources = g.Sources, Targets = g.Targets, Nights = g.Nights, R = g.R, HasCurse = g.HasCurse, CurseFrom = g.CurseFrom, CurseUntil = g.CurseUntil, AltDemon = ReadAlt(doubles, ref dPos, subsets, factor.PeopleCount) };
        }
        // Then the contested sightings' alternatives, person by person (Codex on #243).
        for (int p = 0; p < factor.Contests.Length; p++)
        {
            var ct = factor.Contests[p];
            if (ct == null)
                continue;
            int ms = ct.Alt.Length;
            ct.GuardAlt = new double[ms][];
            for (int m = 0; m < ms; m++)
                ct.GuardAlt[m] = SliceDoubles(doubles, ref dPos, subsets);
            ct.ConvGuardAlt = new double[ct.Sighters.Length][][];
            for (int j = 0; j < ct.Sighters.Length; j++)
            {
                if (ct.ConvAlt.Length <= j || ct.ConvAlt[j] == null)
                    continue;
                ct.ConvGuardAlt[j] = new double[ms][];
                for (int m = 1; m <= ms; m++)
                {
                    if ((m & (1 << j)) == 0)
                        continue;
                    ct.ConvGuardAlt[j][m - 1] = SliceDoubles(doubles, ref dPos, subsets);
                }
            }
        }
    }

    /// <summary>A contest's per-subset values as GuardedMix's alt (one value per row).</summary>
    private static double[][] Column(double[] values)
    {
        var col = new double[values.Length][];
        for (int t = 0; t < values.Length; t++)
            col[t] = new[] { values[t] };
        return col;
    }

    private static double[][] ReadAlt(double[] doubles, ref int dPos, int subsets, int n)
    {
        var alt = new double[subsets][];
        for (int t = 0; t < subsets; t++)
            alt[t] = SliceDoubles(doubles, ref dPos, n);
        return alt;
    }

    /// <summary>The demon profile of person i with the world's holding guards mixed in: the
    /// guards whose Warden and guarded person are both good here (not evil, not the demon,
    /// not the converted).</summary>
    private static double GuardedDemon(GuardSet g, int i, int evilMask, int convIdx, int demonIdx, double usual) =>
        GuardedMix(g, evilMask, convIdx, demonIdx, usual, g.AltDemon, i);

    /// <summary>Good on the guard's night: not evil, not the demon, and not the converted
    /// person while the curse holds (Codex on #243).</summary>
    private static bool GoodOnNight(GuardSet g, int x, int night, int evilMask, int convIdx, int demonIdx)
    {
        if ((evilMask & (1 << x)) != 0 || x == demonIdx)
            return false;
        if (x != convIdx)
            return true;
        int tick = night * 4 + 3;
        return !(g.HasCurse && tick >= g.CurseFrom && tick < g.CurseUntil);
    }

    /// <summary>The mixture over which holding guards held. alt[T - 1][i] is the demon profile
    /// with the attacks of subset T; with i &lt; 0, alt[T - 1][0] (a contest's alternative).</summary>
    private static double GuardedMix(GuardSet g, int evilMask, int convIdx, int demonIdx, double usual, double[][] alt, int i)
    {
        int h = 0;
        for (int j = 0; j < g.Sources.Length; j++)
        {
            if (GoodOnNight(g, g.Sources[j], g.Nights[j], evilMask, convIdx, demonIdx) && GoodOnNight(g, g.Targets[j], g.Nights[j], evilMask, convIdx, demonIdx))
                h |= 1 << j;
        }
        if (h == 0)
            return usual;
        // The Demon visits one door a night: of the holding guards on one night, at most one
        // held (Codex on #243). Each night is a choice of none (1 - the sum of their R) or one
        // of them (its R), the sum scaled to 1 if it goes over; nights are independent.
        double total = 0.0;
        for (int sub = h; ; sub = (sub - 1) & h)
        {
            double w = 1.0;
            bool ok = true;
            for (int j = 0; j < g.Sources.Length && ok; j++)
            {
                if ((h & (1 << j)) == 0)
                    continue;
                bool first = true;   // the first holding guard of its night carries that night's weight
                double sumR = 0.0;
                int chosen = 0;
                for (int q = 0; q < g.Sources.Length; q++)
                {
                    if ((h & (1 << q)) == 0 || g.Nights[q] != g.Nights[j])
                        continue;
                    if (q < j)
                        first = false;
                    sumR += g.R[q];
                    if ((sub & (1 << q)) != 0)
                        chosen++;
                }
                if (chosen > 1)
                {
                    ok = false;
                    break;
                }
                if (!first)
                    continue;
                double scale = sumR > 1.0 ? 1.0 / sumR : 1.0;
                double wNight = Math.Max(0.0, 1.0 - sumR * scale);
                for (int q = 0; q < g.Sources.Length; q++)
                {
                    if ((h & (1 << q)) != 0 && g.Nights[q] == g.Nights[j] && (sub & (1 << q)) != 0)
                        wNight = g.R[q] * scale;
                }
                w *= wNight;
            }
            if (ok)
                total += w * (sub == 0 ? usual : (i >= 0 ? alt[sub - 1][i] : alt[sub - 1][0]));
            if (sub == 0)
                break;
        }
        return total;
    }

    private static double[] SliceDoubles(double[] src, ref int pos, int count)
    {
        if (count <= 0)
        {
            return Array.Empty<double>();
        }
        double[] dst = new double[count];
        Array.Copy(src, pos, dst, 0, count);
        pos += count;
        return dst;
    }

    private static SceneTableData ReadSceneTable(int n, int[] metaInts, ref int iPos, double[] metaDoubles, ref int dPos)
    {
        int victimIdx = metaInts[iPos++];
        int traceCount = metaInts[iPos++];
        bool twoCited = metaInts[iPos++] != 0;
        bool hasCross = metaInts[iPos++] != 0;
        bool hasCrossConv = metaInts[iPos++] != 0;

        var st = new SceneTableData
        {
            VictimIdx = victimIdx,
            SceneTraceCount = traceCount,
            TwoCited = twoCited,
            W1 = SliceDoubles(metaDoubles, ref dPos, n),
            W2 = twoCited ? SliceDoubles(metaDoubles, ref dPos, n) : Array.Empty<double>(),
            CrossGood = hasCross ? SliceDoubles(metaDoubles, ref dPos, n) : Array.Empty<double>(),
            CrossMinion = hasCross ? SliceDoubles(metaDoubles, ref dPos, n) : Array.Empty<double>(),
            CrossConverted = (hasCross && hasCrossConv) ? SliceDoubles(metaDoubles, ref dPos, n) : Array.Empty<double>(),
        };
        return st;
    }

    public static double ScoreWorld(long packedWorld, int factorHandle)
    {
        var factor = SolverContext.GetMovementFactor(factorHandle);
        if (factor == null)
        {
            return 1.0;
        }
        return ScoreMixed(new WorldEntry(packedWorld), factor);
    }

    public static double[] ScoreWorlds(long[] packedWorlds, int factorHandle)
    {
        double[] outScores = new double[packedWorlds.Length];
        var factor = SolverContext.GetMovementFactor(factorHandle);
        if (factor == null)
        {
            Array.Fill(outScores, 1.0);
            return outScores;
        }
        for (int i = 0; i < packedWorlds.Length; i++)
        {
            outScores[i] = ScoreMixed(new WorldEntry(packedWorlds[i]), factor);
        }
        return outScores;
    }

    /// <summary>ScoreWorldCore, mixed over each Night Watch list being sound or broken
    /// (CompiledMovementFactor.ListMixWatcher).</summary>
    private static double ScoreMixed(WorldEntry world, CompiledMovementFactor? factor)
    {
        if (factor == null)
            return 1.0;
        if (factor.Dark != null)
            return ScoreDark(world, factor.Dark);
        if (factor.ListMixWatcher < 0)
            return ScoreWorldCore(world, factor);
        bool evilTeller = (world.Evil & (1 << factor.ListMixWatcher)) != 0
            || (factor.ListMixToldCursed && world.ConvertedOrMinusOne == factor.ListMixWatcher)
            || RoleConstraintsKernel.PassersEvil(factor.ListMixPassers, world.Evil, world.ConvertedOrMinusOne);
        if (evilTeller && factor.ListMixEvilTakesAlt)
            return factor.ListMixAltScale * ScoreMixed(world, factor.ListMixAlt);
        // A good teller's reading under a fallen omen, in a world where its claimant truly held
        // Ill-Omened, was poisoned: the broken branch outright (its walk still counts there).
        if (!evilTeller && factor.ListMixOmenMask != 0 && world.EffectiveModifier == WorldEntry.ModIllOmened
            && (world.Holders & factor.ListMixOmenMask) != 0)
            return factor.ListMixAltScale * ScoreMixed(world, factor.ListMixAlt);
        double sound = factor.ListMixSoundZero ? 0.0 : ScoreMixed(world, factor.ListMixNext);
        if (evilTeller)
            return sound;
        double b = factor.ListMixBroken;
        if (b == 0.0)
            return sound;   // a teller's spare counts (_spare_counts): only an evil teller reads the other branch
        // Both on the sound branch's scale: the broken branch divides by the sound branch's
        // good profiles (NormGood, SetListNorm).
        return (1.0 - b) * sound + b * factor.ListMixAltScale * ScoreMixed(world, factor.ListMixAlt);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double ScoreWorldCore(WorldEntry world, CompiledMovementFactor factor)
    {
        double share = factor.DayDemonShare;
        if (share <= 0.0)
            return ScoreTyped(world, factor, false);
        // The demon's type is one hidden fact for the whole case: score the world as a walking
        // demon and as a Hexer (out at night like a minion, times the chance its hexes drew
        // these victims), then mix: (1-s)*walk + s*day*hex.
        if (share >= 1.0)
            return ScoreDayType(world, factor);
        double walk = ScoreTyped(world, factor, false);
        return (1.0 - share) * walk + share * ScoreDayType(world, factor);
    }

    /// <summary>
    /// The Hexer world: out at night like a minion, times HexFactor. A Scion succession is
    /// mixed branch by branch, 0.5 * direct * hex(direct) + 0.5 * (pre x post) * hex(split),
    /// where in the split branch the kills before the execution are the executed demon's
    /// hexes. Either side may be absent: no movement split keeps direct movement in the
    /// split branch, no hex succession keeps the direct hexes.
    /// </summary>
    private static double ScoreDayType(WorldEntry world, CompiledMovementFactor factor)
    {
        int dIdx = world.DemonOrMinusOne;
        int evil = world.Evil;
        if (factor.Maniac != null && dIdx >= 0)
            return ManiacScore(world, factor, true);
        double direct = DirectScore(world, factor, true);
        double hexDirect = HexFactor(world, factor, -1, 0);
        double moveSplit = direct;
        bool haveMove = false;
        int execIdx = -1;
        if (dIdx >= 0)
        {
            foreach (var split in factor.ScionSplits)
            {
                if (SuccessionApplies(split.ExecutedIdx, split.AliveDemonMask, dIdx, evil))
                {
                    moveSplit = SplitScore(world, factor, split, true);
                    haveMove = true;
                    execIdx = split.ExecutedIdx;
                    break;
                }
            }
        }
        double hexSplit = hexDirect;
        bool haveHex = false;
        if (dIdx >= 0)
        {
            foreach (var sc in factor.HexSuccessions)
            {
                // Same executed person as the movement split when there is one.
                if ((execIdx < 0 || sc.ExecutedIdx == execIdx) && SuccessionApplies(sc.ExecutedIdx, sc.AliveDemonMask, dIdx, evil))
                {
                    hexSplit = HexFactor(world, factor, sc.ExecutedIdx, sc.ExecDay);
                    haveHex = true;
                    break;
                }
            }
        }
        if (!haveMove && !haveHex)
            return direct * hexDirect;
        return 0.5 * direct * hexDirect + 0.5 * moveSplit * hexSplit;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool SuccessionApplies(int execIdx, int aliveDemonMask, int dIdx, int evil) =>
        execIdx != dIdx && (evil & (1 << execIdx)) != 0 && (aliveDemonMask & (1 << dIdx)) != 0;

    /// <summary>
    /// For a Hexer world: the product over kills of how likely the hex drew this victim,
    /// relative to a walking demon choosing among all the living good. Per kill:
    /// sum over the victim's places L of P(the demon hexed L that day) * goodAlive / goodRegulars(L),
    /// plus HexFloor for a regular place nobody knows of (an unlearned haunt).
    /// </summary>
    internal static double HexFactor(WorldEntry world, CompiledMovementFactor factor) =>
        HexFactor(world, factor, -1, 0);

    /// <summary>With priorIdx &gt;= 0, kills on nights before priorUntil are scored as priorIdx's
    /// hexes (a Scion succession: the executed demon struck those). With maniac &gt;= 0, the nights that Minion hunted are none of the hex's.</summary>
    internal static double HexFactor(WorldEntry world, CompiledMovementFactor factor, int priorIdx, int priorUntil, int maniac = -1, int bell = -1)
    {
        int curIdx = world.DemonOrMinusOne;
        if (curIdx < 0 || factor.HexKills.Length == 0)
            return 1.0;
        int evil = world.Evil;
        double m = 1.0;
        foreach (var hk in factor.HexKills)
        {
            if (maniac >= 0 && factor.Maniac != null && Hunts(factor.Maniac, maniac, bell, hk.Night))
                continue;
            int dIdx = priorIdx >= 0 && hk.Night < priorUntil ? priorIdx : curIdx;
            int goodAlive = System.Numerics.BitOperations.PopCount((uint)(hk.AliveMask & ~evil));
            double s = 0.0;
            for (int p = 0; p < hk.RegMasks.Length; p++)
            {
                int goodRegs = System.Numerics.BitOperations.PopCount((uint)(hk.RegMasks[p] & ~evil & hk.AliveMask));
                if (goodRegs <= 0)
                    continue;
                s += hk.Shares[p][dIdx] * goodAlive / goodRegs;
            }
            m *= s + factor.HexFloor;
        }
        return m;
    }

    private static double ScoreTyped(WorldEntry world, CompiledMovementFactor factor, bool dayType)
    {
        int dIdx = world.DemonOrMinusOne;
        int evil = world.Evil;
        if (factor.Maniac != null && dIdx >= 0 && !dayType)
            return ManiacScore(world, factor);
        double direct = DirectScore(world, factor, dayType);
        var splits = factor.ScionSplits;
        for (int k = 0; k < splits.Length; k++)
        {
            var split = splits[k];
            if (dIdx >= 0 && SuccessionApplies(split.ExecutedIdx, split.AliveDemonMask, dIdx, evil))
            {
                return 0.5 * direct + 0.5 * SplitScore(world, factor, split, dayType);
            }
        }
        return direct;
    }

    /// <summary>`maniac`: -1 where the script has one and it wasn't dealt, for a Monitor that names a Minion; -2 otherwise.</summary>
    private static double DirectScore(WorldEntry world, CompiledMovementFactor factor, bool dayType, int maniac = -2) =>
        BaseScore(
            factor.PeopleCount,
            world.Evil,
            world.ConvertedOrMinusOne,
            world.DemonOrMinusOne,
            factor.HasConvertedProfiles,
            factor.ProfGood,
            factor.ProfMinion,
            dayType ? factor.ProfMinion : factor.ProfDemon,
            factor.ProfConverted,
            factor.SceneTables,
            factor.TracePasserEps,
            factor.TraceUnknownWeight,
            factor.Contests,
            factor.ContestTruth,
            dayType,
            factor.Guards,
            factor.NormGood,
            UnrequitedHolder(world, factor),
            factor.ProfUnrequited)
        * MonitorScoreWorld(world, factor.MonitorTables, dayType, -1, 0, maniac);

    /// <summary>The good Unrequited holder whose own profile column applies in this world, or -1
    /// (burdens prototype). The Scion split branches keep the plain good column (an
    /// approximation, as are the sighting contests' and death scenes' good columns).</summary>
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static int UnrequitedHolder(WorldEntry world, CompiledMovementFactor factor)
    {
        if (factor.ProfUnrequited.Length == 0 || world.EffectiveModifier != WorldEntry.ModUnrequited || world.Holders == 0)
            return -1;
        int h = System.Numerics.BitOperations.TrailingZeroCount((uint)world.Holders);
        if ((world.Evil & (1 << h)) != 0 || world.ConvertedOrMinusOne == h)
            return -1;
        return h;
    }

    /// <summary>The succession branch's movement: before the execution scored with the
    /// executed person as demon, after it with the successor.</summary>
    private static double SplitScore(WorldEntry world, CompiledMovementFactor factor, ScionSplitData split, bool dayType)
    {
        int evil = world.Evil;
        int convIdx = world.ConvertedOrMinusOne;
        double preS = BaseScore(
            factor.PeopleCount, evil, convIdx, split.ExecutedIdx, false,
            split.PreGood, split.PreMinion, dayType ? split.PreMinion : split.PreDemon, Array.Empty<double>(),
            split.PreScenes, factor.TracePasserEps, factor.TraceUnknownWeight, null, 1.0, dayType, split.PreGuards, split.NormPreGood);
        double postS = BaseScore(
            factor.PeopleCount, evil, convIdx, world.DemonOrMinusOne, false,
            split.PostGood, split.PostMinion, dayType ? split.PostMinion : split.PostDemon, Array.Empty<double>(),
            split.PostScenes, factor.TracePasserEps, factor.TraceUnknownWeight, null, 1.0, dayType, split.PostGuards, split.NormPostGood);
        return preS * postS * MonitorScoreWorld(world, factor.MonitorTables, dayType, split.ExecutedIdx, split.ExecDay);
    }

    /// <summary>How well one person's evenings fit this world, before the divisor. `hunts`: they read the Demon's column
    /// (the Demon, or the Maniac in its place). `balance`: the contests whose C weighs an invented word, the same whoever
    /// did the killing.</summary>
    private static double PersonValue(
        int i,
        int evilMask,
        int convIdx,
        int demonIdx,
        bool hunts,
        bool hasConvertedProfiles,
        double[] profGood,
        double[] profMinion,
        double[] profDemon,
        double[] profConverted,
        SightingContest?[]? contests,
        SightingContest?[]? balance,
        double contestTruth,
        bool dayType,
        GuardSet? guards,
        int unreqIdx,
        double[]? profUnreq)
    {
        double pVal;
        int align;   // 0 good, 1 minion, 2 demon, 3 converted: the contest's Alt column
        if (convIdx == i && hasConvertedProfiles)
        {
            pVal = profConverted[i];
            align = 3;
        }
        else if (hunts)
        {
            pVal = profDemon[i];
            align = dayType ? 1 : 2;
            if (guards != null && !dayType)
                pVal = GuardedDemon(guards, i, evilMask, convIdx, demonIdx, pVal);
        }
        else if ((evilMask & (1 << i)) != 0)
        {
            pVal = profMinion[i];
            align = 1;
        }
        else
        {
            pVal = i == unreqIdx && profUnreq != null ? profUnreq[i] : profGood[i];
            align = 0;
        }
        if (contests != null && i < contests.Length && contests[i] is SightingContest ct
            && balance != null && i < balance.Length && balance[i] is SightingContest bal)
        {
            int m = 0;
            int convJ = -1;   // a sighter converted by the curse in this world
            for (int j = 0; j < ct.Sighters.Length; j++)
            {
                int s = ct.Sighters[j];
                if ((evilMask & (1 << s)) != 0 || demonIdx == s)
                    m |= 1 << j;
                else if (convIdx == s && ct.ConvAlt[j] != null)
                    convJ = j;
            }
            if (convJ >= 0)
            {
                int mc = m | (1 << convJ);
                double altV = ct.ConvAlt[convJ][mc - 1][align];
                if (align == 2 && guards != null && ct.ConvGuardAlt != null && ct.ConvGuardAlt[convJ] != null && ct.ConvGuardAlt[convJ][mc - 1] != null)
                    altV = GuardedMix(guards, evilMask, convIdx, demonIdx, altV, Column(ct.ConvGuardAlt[convJ][mc - 1]), -1);
                pVal = contestTruth * pVal + (1.0 - contestTruth) * bal.ConvC[convJ][mc - 1] * altV;
            }
            else if (m != 0)
            {
                double altV = ct.Alt[m - 1][align];
                if (align == 2 && guards != null && ct.GuardAlt != null)
                    altV = GuardedMix(guards, evilMask, convIdx, demonIdx, altV, Column(ct.GuardAlt[m - 1]), -1);
                pVal = contestTruth * pVal + (1.0 - contestTruth) * bal.C[m - 1] * altV;
            }
        }
        return pVal;
    }

    private static double BaseScore(
        int nPeople,
        int evilMask,
        int convIdx,
        int demonIdx,
        bool hasConvertedProfiles,
        double[] profGood,
        double[] profMinion,
        double[] profDemon,
        double[] profConverted,
        SceneTableData[] sceneTables,
        double eps,
        double unkWeight,
        SightingContest?[]? contests = null,
        double contestTruth = 1.0,
        bool dayType = false,
        GuardSet? guards = null,
        double[]? normGood = null,
        int unreqIdx = -1,
        double[]? profUnreq = null)
    {
        double[] divisor = normGood ?? profGood;
        double result = 1.0;
        for (int i = 0; i < nPeople; i++)
        {
            double pVal = PersonValue(i, evilMask, convIdx, demonIdx, demonIdx == i, hasConvertedProfiles, profGood, profMinion, profDemon,
                profConverted, contests, contests, contestTruth, dayType, guards, unreqIdx, profUnreq);
            result *= Math.Max(pVal, GdFloor1e30) / Math.Max(divisor[i], GdFloor1e30);
        }
        result *= SceneScore(evilMask, convIdx, demonIdx, sceneTables, eps, unkWeight);
        return result;
    }

    private static double SceneScore(
        int evilMask,
        int convIdx,
        int demonIdx,
        SceneTableData[] sceneTables,
        double eps,
        double unkWeight)
    {
        if (demonIdx < 0 || sceneTables.Length == 0)
        {
            return 1.0;
        }
        double total = 1.0;
        for (int s = 0; s < sceneTables.Length; s++)
        {
            var st = sceneTables[s];
            total *= SceneOne(evilMask, convIdx, demonIdx, st, eps, unkWeight);
        }
        return total;
    }

    /// <summary>One scene where the Demon killed: one trace is its own, and a second a passer's.</summary>
    private static double SceneOne(int evilMask, int convIdx, int demonIdx, SceneTableData st, double eps, double unkWeight)
    {
        double w1d = st.W1[demonIdx];
        if (st.TwoCited)
        {
            double w2d = st.W2[demonIdx];
            double ep2 = PasserExpectedWeight(evilMask, convIdx, demonIdx, st, st.W2, eps, unkWeight);
            double ep1 = PasserExpectedWeight(evilMask, convIdx, demonIdx, st, st.W1, eps, unkWeight);
            return 0.5 * (w1d * ep2 + w2d * ep1);
        }
        if (st.SceneTraceCount >= 2)
        {
            double epSingle = PasserExpectedWeight(evilMask, convIdx, demonIdx, st, st.W1, eps, unkWeight);
            return 0.5 * w1d + 0.5 * epSingle;
        }
        return w1d;
    }

    private static double PasserExpectedWeight(
        int evilMask,
        int convIdx,
        int demonIdx,
        SceneTableData st,
        double[] traceWeights,
        double eps,
        double unkWeight,
        int atHome = -1)
    {
        double num = eps * unkWeight;
        double den = eps;
        int nPeople = traceWeights.Length;
        bool hasCrossConv = st.CrossConverted.Length == nPeople;
        bool hasCross = st.CrossGood.Length == nPeople;

        for (int j = 0; j < nPeople; j++)
        {
            if (j == demonIdx || j == st.VictimIdx || j == atHome)
            {
                continue;
            }
            double cp = 0.0;
            if (hasCross)
            {
                if (convIdx == j && hasCrossConv)
                {
                    cp = st.CrossConverted[j];
                }
                else if ((evilMask & (1 << j)) != 0)
                {
                    cp = st.CrossMinion[j];
                }
                else
                {
                    cp = st.CrossGood[j];
                }
            }
            if (cp > 0.0)
            {
                num += cp * traceWeights[j];
                den += cp;
            }
        }
        return num / Math.Max(den, 1e-12);
    }

    private readonly struct PackedCardsBuf
    {
        public readonly int[] Ints;
        public readonly double[] Doubles;
        public readonly int CardCount;

        public PackedCardsBuf(int[] ints, double[] doubles, int cardCount)
        {
            Ints = ints;
            Doubles = doubles;
            CardCount = cardCount;
        }
    }

    private static PackedCardsBuf FilterPackedCards(
        int[] srcInts,
        double[] srcDoubles,
        int summonOffset,
        int summonCount,
        int[] keepIndices)
    {
        int kept = keepIndices.Length;
        int total = kept + summonCount;
        int[] dstInts = new int[total * CardStride];
        double[] dstDoubles = new double[total * 2];
        for (int i = 0; i < kept; i++)
        {
            int si = keepIndices[i];
            Array.Copy(srcInts, si * CardStride, dstInts, i * CardStride, CardStride);
            dstDoubles[i * 2] = srcDoubles[si * 2];
            dstDoubles[i * 2 + 1] = srcDoubles[si * 2 + 1];
        }
        if (summonCount > 0)
        {
            Array.Copy(srcInts, summonOffset * CardStride, dstInts, kept * CardStride, summonCount * CardStride);
            Array.Copy(srcDoubles, summonOffset * 2, dstDoubles, kept * 2, summonCount * 2);
        }
        return new PackedCardsBuf(dstInts, dstDoubles, kept);
    }

    private static PackedCardsBuf WithForcedOutings(
        PackedCardsBuf told,
        int summonCount,
        int[] routeHeader,
        int[] personHomes,
        int[] personDeaths,
        double nwErr,
        int baseNextIncTok)
    {
        int n = personHomes.Length;
        int[] raw = EvaluateRoutes(routeHeader, personHomes, personDeaths, Array.Empty<int>(), told.Ints, told.Doubles);
        int flCnt = raw[1];
        int mPos = 2 + flCnt;
        int mCnt = raw[mPos];
        int forcedCount = 0;
        for (int ni = 0; ni < mCnt; ni++)
        {
            int b = mPos + 1 + ni * 3;
            if (raw[b + 1] > 0)
            {
                int mask = raw[b + 2];
                for (int p = 0; p < n; p++)
                {
                    if ((mask & (1 << p)) != 0)
                    {
                        forcedCount++;
                    }
                }
            }
        }
        if (forcedCount == 0)
        {
            return told;
        }
        int newCardCount = told.CardCount + forcedCount;
        int total = newCardCount + summonCount;
        int[] dstInts = new int[total * CardStride];
        double[] dstDoubles = new double[total * 2];
        Array.Copy(told.Ints, 0, dstInts, 0, told.CardCount * CardStride);
        Array.Copy(told.Doubles, 0, dstDoubles, 0, told.CardCount * 2);

        int wi = told.CardCount;
        int incTok = baseNextIncTok;
        for (int ni = 0; ni < mCnt; ni++)
        {
            int b = mPos + 1 + ni * 3;
            int night = raw[b];
            int compCnt = raw[b + 1];
            int foMask = raw[b + 2];
            if (compCnt <= 0)
            {
                continue;
            }
            for (int p = 0; p < n; p++)
            {
                if ((foMask & (1 << p)) == 0)
                {
                    continue;
                }
                int off = wi * CardStride;
                dstInts[off] = KindSighting;
                dstInts[off + 1] = 0;
                dstInts[off + 2] = -1;
                dstInts[off + 3] = p;
                dstInts[off + 4] = 1 << p;
                dstInts[off + 5] = 0;
                dstInts[off + 7] = 0;
                dstInts[off + 8] = 0;
                dstInts[off + 9] = night;
                dstInts[off + 10] = -1;
                dstInts[off + 12] = -1;
                dstInts[off + 13] = -1;
                dstInts[off + 14] = -2;
                dstInts[off + 15] = incTok++;
                dstDoubles[wi * 2] = 1.0;
                dstDoubles[wi * 2 + 1] = nwErr;
                wi++;
            }
        }
        if (summonCount > 0)
        {
            Array.Copy(told.Ints, told.CardCount * CardStride, dstInts, newCardCount * CardStride, summonCount * CardStride);
            Array.Copy(told.Doubles, told.CardCount * 2, dstDoubles, newCardCount * 2, summonCount * 2);
        }
        return new PackedCardsBuf(dstInts, dstDoubles, newCardCount);
    }

    private static double[] ProfilesCached(
        bool includeConverted,
        int[] personHomes,
        int[] personDeaths,
        int[] demonEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        PackedCardsBuf buf)
    {
        var key = new SolverContext.ProfileCacheKey(
            includeConverted, personHomes, personDeaths, demonEvents,
            hasCurse, curseFrom, curseUntil, buf.Ints, buf.Doubles);
        if (SolverContext.TryGetLiveProfiles(in key, out double[] cached))
        {
            return cached;
        }
        double[] res = ComputeAllProfiles(
            includeConverted, personHomes, personDeaths, demonEvents,
            hasCurse, curseFrom, curseUntil, buf.Ints, buf.Doubles);
        SolverContext.StoreLiveProfiles(in key, res);
        return res;
    }

    private static int FaceChanceBits(double v) =>
        (int)Math.Round(v * 1e9, MidpointRounding.AwayFromZero);

    private static double Clamp01(double v) => v < 0.0 ? 0.0 : (v > 1.0 ? 1.0 : v);

    private static double FaceTold(double fc, List<(int Who, double Weight)>? toldList, int personIdx)
    {
        if (toldList == null)
        {
            return fc;
        }
        double rest = 1.0;
        double mine = 0.0;
        for (int i = 0; i < toldList.Count; i++)
        {
            var entry = toldList[i];
            if (personIdx < 0 || entry.Who != personIdx)
            {
                rest *= 1.0 - entry.Weight;
            }
            else
            {
                mine = entry.Weight;
            }
        }
        double worn = mine + (1.0 - mine) * fc;
        if (mine < 1.0)
        {
            worn = Math.Min(worn, OwnFaceExcuseMax * fc);
        }
        return rest * worn;
    }

    /// <summary>1:1 port of LiveActivityBase.says_there: whether cards have personIdx saying they
    /// were out on targetBlock on night themselves.</summary>
    private static bool SaysThere(int[] ints, int cardCount, int personIdx, int night, int targetBlock)
    {
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int flags = ints[off + 1];
            if (ints[off + 2] != personIdx || (flags & (FlagQuoted | FlagHasRelaySource)) != 0 || ints[off + 9] != night)
            {
                continue;
            }
            int kind = ints[off];
            if (kind == KindSighting && (flags & FlagAdmitted) != 0 && ints[off + 10] == targetBlock)
            {
                return true;
            }
            if (kind != KindReport)
            {
                continue;
            }
            switch (ints[off + 7])
            {
                case MoveRoleLamplighter:
                case MoveRoleSexton:
                    return true;
                case MoveRoleNightwatch:
                    if ((ints[off + 11] >= 0 ? ints[off + 11] : ints[off + 10]) == targetBlock)
                    {
                        return true;
                    }
                    break;
                case MoveRoleMedium:
                    if (ints[off + 11] == targetBlock)
                    {
                        return true;
                    }
                    break;
                case MoveRoleWarden:
                case MoveRoleConfessor:
                    if (ints[off + 11] >= 0 && ints[off + 11] == targetBlock)
                    {
                        return true;
                    }
                    break;
            }
        }
        return false;
    }

    private static void RecomputeFaceFields(
        PackedCardsBuf buf,
        int[] personDeaths,
        double faceShare,
        int faceEnds,
        double faceAfterEnd,
        int innocentsMask,
        int[] faceIdleByRole,
        double nwErr,
        double[] baseCardReportErrs,
        int[] srcOrigIdx)
    {
        if (faceShare <= 0.0)
        {
            return;
        }
        int n = personDeaths.Length;
        int cardCount = buf.CardCount;
        int[] ints = buf.Ints;
        double[] doubles = buf.Doubles;

        // Gather tolled nights from unquoted Sexton reports.
        var tolledNights = new HashSet<int>();
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            if (ints[off] == KindReport && ints[off + 7] == MoveRoleSexton && (ints[off + 1] & FlagQuoted) == 0)
            {
                int tn = ints[off + 9] >= 0 ? ints[off + 9] : ints[off + 17];
                tolledNights.Add(tn);
            }
        }

        // Gather unquoted own_face claims (1:1 port of LiveActivityBase.own_faces; Michael, Dec 27).
        double ownAny = 0.0;
        int ownAnyTellersMask = 0;
        Dictionary<int, List<(int Who, double Weight)>>? ownByNight = null;
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            if (ints[off] != KindOwnFace || (ints[off + 1] & FlagQuoted) != 0)
            {
                continue;
            }
            int ng = ints[off + 9];
            // Matches live_activity_pack.gd: nights >= face.ends are in tolled_nights when after_end <= 0.
            if (ng < 0 || tolledNights.Contains(ng) || (faceAfterEnd <= 0.0 && ng >= faceEnds))
            {
                continue;
            }
            double told = Clamp01(doubles[c * 2]);
            if (told <= 0.0)
            {
                continue;
            }
            int who = ints[off + 2];
            if (told > ownAny)
            {
                ownAny = told;
            }
            if (who >= 0)
            {
                ownAnyTellersMask |= 1 << who;
            }
            ownByNight ??= new Dictionary<int, List<(int Who, double Weight)>>();
            if (!ownByNight.TryGetValue(ng, out var list))
            {
                list = new List<(int Who, double Weight)>(2);
                ownByNight[ng] = list;
            }
            bool found = false;
            for (int i = 0; i < list.Count; i++)
            {
                if (list[i].Who == who)
                {
                    if (told > list[i].Weight)
                    {
                        list[i] = (who, told);
                    }
                    found = true;
                    break;
                }
            }
            if (!found)
            {
                list.Add((who, told));
            }
        }

        // Compute face_used and glimpsedMask per night from proven innocents.
        var usedByNight = new Dictionary<int, double>();
        var glimpsedMaskByNight = new Dictionary<int, int>();
        double stayHome = StayHomeWalk;
        double unclaimedWalk = 0.85 * stayHome + 0.15 * 1.0;

        if (innocentsMask != 0)
        {
            for (int who = 0; who < n; who++)
            {
                int whoBit = 1 << who;
                if ((innocentsMask & whoBit) == 0)
                {
                    continue;
                }
                var heard = new Dictionary<int, double>();
                var knownOut = new Dictionary<int, double>();
                for (int c = 0; c < cardCount; c++)
                {
                    int off = c * CardStride;
                    int kind = ints[off];
                    int flags = ints[off + 1];
                    int nightC = ints[off + 9];
                    double wc = Clamp01(doubles[c * 2]);
                    bool subjsHas = (ints[off + 4] & whoBit) != 0;
                    bool eligible = kind == KindSighting
                        && (flags & (FlagQuoted | FlagComplete | FlagAdmitted | FlagHasGuardClaim | FlagDutyOnly)) == 0
                        && ints[off + 2] >= 0;
                    if (eligible && subjsHas)
                    {
                        double prev = heard.TryGetValue(nightC, out double hv) ? hv : 0.0;
                        heard[nightC] = Math.Max(prev, wc);
                    }
                    else if ((flags & FlagQuoted) != 0)
                    {
                        continue;
                    }
                    else if (kind == KindSighting && (flags & FlagAdmitted) != 0 && subjsHas)
                    {
                        double prev = knownOut.TryGetValue(nightC, out double kv) ? kv : 0.0;
                        knownOut[nightC] = Math.Max(prev, wc);
                    }
                    else if (kind == KindReport && ints[off + 7] == MoveRoleConfessor && ints[off + 16] == who)
                    {
                        double prev = knownOut.TryGetValue(nightC, out double kv) ? kv : 0.0;
                        knownOut[nightC] = Math.Max(prev, wc);
                    }
                }
                if (heard.Count == 0)
                {
                    continue;
                }
                var ri = RoleOf(who, -1, 0, 0, false, ints, cardCount);
                // RoleOf returns -5 for an implicit Medium inferred from an unquoted relay (Codex on #1338).
                bool hasRole = ri.RoleToken != 0;
                double strength = 0.0;
                if (hasRole)
                {
                    strength = AnyHearing(who, ints, cardCount) ? RoleHearing(who, ri.RoleToken, ri.MoveRoleCode, ints, doubles, cardCount) : 1.0;
                }
                double wHome = hasRole ? (0.85 + ((ri.IsNightWalk ? WalkerClaimHome : 1.0) - 0.85) * strength) : 0.85;
                double wGift = hasRole ? (0.15 + ((ri.IsNightWalk ? WalkerClaimGift : 0.0) - 0.15) * strength) : 0.15;
                double walk = wHome * stayHome + wGift * 1.0;
                double still = unclaimedWalk + (stayHome - unclaimedWalk) * strength;
                int idleThrough = (ri.MoveRoleCode >= 0 && ri.MoveRoleCode < faceIdleByRole.Length) ? faceIdleByRole[ri.MoveRoleCode] : -1;

                foreach (var kvp in heard)
                {
                    int night = kvp.Key;
                    double hw = kvp.Value;
                    bool broken = false;
                    double visitRate = 0.0;
                    for (int c = 0; c < cardCount; c++)
                    {
                        int off = c * CardStride;
                        if (ints[off] != KindSecretClaim || (ints[off + 1] & FlagQuoted) != 0 || (ints[off + 1] & FlagClaimWalks) == 0)
                        {
                            continue;
                        }
                        int subj = ints[off + 3] >= 0 ? ints[off + 3] : ints[off + 2];
                        if (subj != who)
                        {
                            continue;
                        }
                        if (ints[off + 17] >= 0 && night >= ints[off + 17])
                        {
                            broken = true;
                            break;
                        }
                    }
                    if (!broken)
                    {
                        for (int c = 0; c < cardCount; c++)
                        {
                            int off = c * CardStride;
                            if (ints[off] != KindSecretClaim || (ints[off + 1] & FlagQuoted) != 0 || (ints[off + 1] & FlagClaimWalks) == 0)
                            {
                                continue;
                            }
                            int subj = ints[off + 3] >= 0 ? ints[off + 3] : ints[off + 2];
                            if (subj != who)
                            {
                                continue;
                            }
                            int from = ints[off + 18];
                            int thru = ints[off + 19] >= 0 ? ints[off + 19] : night;
                            if (night >= from && night <= thru)
                            {
                                double ew = Clamp01(doubles[c * 2]);
                                double vr = stayHome + (0.55 - stayHome) * ew;
                                if (vr > visitRate)
                                {
                                    visitRate = vr;
                                }
                            }
                        }
                    }
                    double bRate = night <= idleThrough ? still : walk;
                    double there = Math.Max(bRate, visitRate) / 4.0;
                    double q = hw * there + (1.0 - hw);
                    double toldOut = knownOut.TryGetValue(night, out double tov) ? tov : 0.0;
                    q = toldOut + (1.0 - toldOut) * q;
                    if (q >= 1.0)
                    {
                        continue;
                    }
                    double prevUsed = usedByNight.TryGetValue(night, out double uv) ? uv : 0.0;
                    usedByNight[night] = prevUsed + (1.0 / Math.Max(q, 0.001) - 1.0);
                    int prevMask = glimpsedMaskByNight.TryGetValue(night, out int mv) ? mv : 0;
                    glimpsedMaskByNight[night] = prevMask | whoBit;
                }
            }
        }

        // Update FlagMayBeFace / [18] / [19] / doubles[c*2+1] for sightings and Night Watch reports.
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            int kind = ints[off];
            int flags = ints[off + 1];
            int cNight = ints[off + 9];
            int origIdx = srcOrigIdx[c];
            double rawErr = (origIdx >= 0 && origIdx < baseCardReportErrs.Length) ? baseCardReportErrs[origIdx] : nwErr;
            if (kind == KindSighting)
            {
                bool eligible = (flags & (FlagQuoted | FlagComplete | FlagAdmitted | FlagHasGuardClaim | FlagDutyOnly)) == 0
                    && ints[off + 2] >= 0;
                if (!eligible)
                {
                    continue;
                }
                int namedMask = ints[off + 4];
                double baseShare = (ownByNight != null && (namedMask & ownAnyTellersMask) == 0)
                    ? (faceShare + (1.0 - faceShare) * ownAny)
                    : faceShare;
                double effShare = cNight >= faceEnds ? baseShare * faceAfterEnd : baseShare;
                if (tolledNights.Contains(cNight) || effShare <= 0.0)
                {
                    ints[off + 1] = flags & ~FlagMayBeFace;
                    ints[off + 18] = 0;
                    ints[off + 19] = 0;
                    doubles[c * 2 + 1] = rawErr;
                    continue;
                }
                int living = 0;
                for (int i = 0; i < n; i++)
                {
                    if (cNight < personDeaths[i])
                    {
                        living++;
                    }
                }
                double fc = Clamp01(effShare / Math.Max(1, living - 1));
                double used = usedByNight.TryGetValue(cNight, out double uv) ? uv : 0.0;
                double fcRest = fc / (1.0 + fc * used);
                int kept = glimpsedMaskByNight.TryGetValue(cNight, out int gm) ? gm : 0;
                if (ownByNight != null && ownByNight.TryGetValue(cNight, out var toldList))
                {
                    double before = fc;
                    fcRest = FaceTold(fcRest, toldList, -1);
                    fc = FaceTold(before, toldList, -1);
                    int there = ints[off + 10];
                    for (int ti = 0; ti < toldList.Count; ti++)
                    {
                        int who = toldList[ti].Who;
                        if (who >= 0 && (namedMask & (1 << who)) != 0)
                        {
                            // Matches live_activity_pack.gd:519 exactly for --tol 0 parity.
                            kept = 1 << who;
                            double whoFc = SaysThere(ints, cardCount, who, cNight, there) ? before : FaceTold(before, toldList, who);
                            if (whoFc > fc)
                            {
                                fc = whoFc;
                            }
                        }
                    }
                }
                ints[off + 1] = flags | FlagMayBeFace;
                doubles[c * 2 + 1] = fcRest;
                if (fcRest < fc)
                {
                    ints[off + 18] = kept;
                    ints[off + 19] = FaceChanceBits(fc);
                }
                else
                {
                    ints[off + 18] = 0;
                    ints[off + 19] = 0;
                }
            }
            else if (kind == KindReport && ints[off + 7] == MoveRoleNightwatch)
            {
                int namedMask = ints[off + 6];
                double baseShare = (ownByNight != null && (namedMask & ownAnyTellersMask) == 0)
                    ? (faceShare + (1.0 - faceShare) * ownAny)
                    : faceShare;
                double effShare = cNight >= faceEnds ? baseShare * faceAfterEnd : baseShare;
                if (tolledNights.Contains(cNight) || effShare <= 0.0
                    // A Night Watch's "didn't see them" is never told of a stolen face, so it takes no error from one.
                    || (ints[off + 16] != 0 && ints[off + 6] == 0))
                {
                    ints[off + 18] = 0;
                    ints[off + 19] = 0;
                    doubles[c * 2 + 1] = rawErr;
                    continue;
                }
                int living = 0;
                for (int i = 0; i < n; i++)
                {
                    if (cNight < personDeaths[i])
                    {
                        living++;
                    }
                }
                double fc = Clamp01(effShare / Math.Max(1, living - 1));
                double used = usedByNight.TryGetValue(cNight, out double uv) ? uv : 0.0;
                double fcRest = fc / (1.0 + fc * used);
                int kept = glimpsedMaskByNight.TryGetValue(cNight, out int gm) ? gm : 0;
                if (ownByNight != null && ownByNight.TryGetValue(cNight, out var toldList))
                {
                    double before = fc;
                    fcRest = FaceTold(fcRest, toldList, -1);
                    fc = FaceTold(before, toldList, -1);
                    int there = ints[off + 11];
                    for (int ti = 0; ti < toldList.Count; ti++)
                    {
                        int who = toldList[ti].Who;
                        if (who >= 0 && (namedMask & (1 << who)) != 0)
                        {
                            kept |= 1 << who;
                            double whoFc = SaysThere(ints, cardCount, who, cNight, there) ? before : FaceTold(before, toldList, who);
                            if (whoFc > fc)
                            {
                                fc = whoFc;
                            }
                        }
                    }
                }
                double clampedRest = Math.Clamp(Math.Max(rawErr, fcRest), nwErr, 0.45);
                doubles[c * 2 + 1] = clampedRest;
                if (fcRest < fc)
                {
                    ints[off + 18] = kept;
                    ints[off + 19] = FaceChanceBits(Math.Clamp(Math.Max(rawErr, fc), nwErr, 0.45));
                }
                else
                {
                    ints[off + 18] = 0;
                    ints[off + 19] = 0;
                }
            }
        }
    }

    private static void RecomputeOwnHomeOutRates(
        PackedCardsBuf buf,
        int[] cardMeta,
        int[] srcOrigIdx,
        double goodOwnAlibiOut,
        double stayHomeAlibiOut)
    {
        int cardCount = buf.CardCount;
        int[] ints = buf.Ints;
        double[] doubles = buf.Doubles;
        for (int c = 0; c < cardCount; c++)
        {
            int origIdx = srcOrigIdx[c];
            if (origIdx < 0 || (cardMeta[origIdx] & 4) == 0)
            {
                continue;
            }
            int off = c * CardStride;
            int who = ints[off + 3] >= 0 ? ints[off + 3] : ints[off + 2];
            var ri = RoleOf(who, -1, 0, 0, false, ints, cardCount);
            if (ri.RoleToken == 0 || ri.IsNightWalk)
            {
                doubles[c * 2 + 1] = goodOwnAlibiOut;
                continue;
            }
            int cNight = ints[off + 9];
            bool useGood = false;
            for (int j = 0; j < cardCount; j++)
            {
                int jOff = j * CardStride;
                int jFlags = ints[jOff + 1];
                if ((jFlags & FlagQuoted) != 0)
                {
                    continue;
                }
                int jKind = ints[jOff];
                if (jKind == KindSecretClaim && (jFlags & FlagClaimWalks) != 0)
                {
                    int jWho = ints[jOff + 3] >= 0 ? ints[jOff + 3] : ints[jOff + 2];
                    if (jWho == who)
                    {
                        useGood = true;
                        break;
                    }
                }
                else if (jKind == KindReport && ints[jOff + 7] == MoveRoleSexton
                    && ints[jOff + 2] == who && ints[jOff + 17] == cNight)
                {
                    useGood = true;
                    break;
                }
            }
            doubles[c * 2 + 1] = useGood ? goodOwnAlibiOut : stayHomeAlibiOut;
        }
    }

    private readonly struct PreparedCards
    {
        public readonly List<int> Nights;
        public readonly int[][] ReportsByNight;
        public readonly int RelevantCount;

        public PreparedCards(List<int> nights, int[][] reportsByNight, int relevantCount)
        {
            Nights = nights;
            ReportsByNight = reportsByNight;
            RelevantCount = relevantCount;
        }
    }

    private static PreparedCards PrepareCardsForProfiles(int[] cardInts)
    {
        int cardCount = cardInts.Length / CardStride;
        var nights = new List<int>(8);
        var relevantIndices = new List<int>(cardCount);
        for (int c = 0; c < cardCount; c++)
        {
            int off = c * CardStride;
            if (IsRelevantCard(cardInts[off], cardInts[off + 7]))
            {
                relevantIndices.Add(c);
                int night = cardInts[off + 9];
                if (night >= 0 && !nights.Contains(night))
                {
                    nights.Add(night);
                }
            }
        }
        int[][] reportsByNight = BuildReportsByNight(nights, relevantIndices, cardInts);
        return new PreparedCards(nights, reportsByNight, relevantIndices.Count);
    }

    private static void ComputeDemonProfilesInto(
        in PreparedCards prep,
        int[] personHomes,
        int[] personDeathBeforeNight,
        int[] demonAttackEvents,
        bool hasCurse,
        int curseFrom,
        int curseUntil,
        int[] cardInts,
        double[] cardDoubles,
        double[] dst,
        int dstOffset)
    {
        int nPeople = personHomes.Length;
        int cardCount = cardInts.Length / CardStride;
        var nights = prep.Nights;
        var reportsByNight = prep.ReportsByNight;

        void EvalPerson(int p)
        {
            dst[dstOffset + p] = ComputePersonLikelihoodCore(
                p, AlignDemon, nights, reportsByNight, personHomes, personDeathBeforeNight,
                demonAttackEvents, hasCurse, curseFrom, curseUntil, cardInts, cardDoubles, cardCount);
        }

        if (nPeople >= 4 && prep.RelevantCount >= 8)
        {
            System.Threading.Tasks.Parallel.For(0, nPeople, EvalPerson);
        }
        else
        {
            for (int p = 0; p < nPeople; p++)
            {
                EvalPerson(p);
            }
        }
    }

    /// <summary>
    /// Builds the card buffer for one sighter-contest alternative (without `fullMask` or `cursedIdx`
    /// statements while cursed, or statements whose passers are all evil), recomputing face and
    /// dynamic out-rate fields and re-inferring forced outings. Shared by ComputeContestBatch and
    /// ComputeManiacVariantsBatch so both paths apply identical rules.
    /// </summary>
    private static PackedCardsBuf BuildAltMinusBuf(
        int fullMask,
        int cursedIdx,
        int[] personHomes,
        int[] personDeaths,
        int[] routeHeader,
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
        bool needFaceCheck,
        bool hasDynamicOutRate,
        int baseCardCount,
        int summonOffset,
        int summonCount,
        int nextIncTok,
        int[] baseInts,
        double[] baseDoubles,
        int[] cardRemoveMask,
        int[] cardCursedMask,
        int[] cardPassers,
        int[] keepBuf,
        bool[]? privExcl,
        out PackedCardsBuf told)
    {
        int cursedBit = cursedIdx >= 0 ? (1 << cursedIdx) : 0;
        int k = 0;
        bool removedFace = false;
        bool removedRole = false;
        for (int c = 0; c < baseCardCount; c++)
        {
            if ((cardRemoveMask[c] & fullMask) != 0 || (cursedBit != 0 && (cardCursedMask[c] & cursedBit) != 0)
                || (privExcl != null && privExcl[c])
                || RoleConstraintsKernel.PassersEvil(cardPassers[c], fullMask, cursedIdx))
            {
                int meta = cardMeta[c];
                if (needFaceCheck && (meta & 1) != 0)
                {
                    removedFace = true;
                }
                if (hasDynamicOutRate && (meta & 2) != 0)
                {
                    removedRole = true;
                }
                continue;
            }
            if (baseInts[c * CardStride] == 0 && (baseInts[c * CardStride + 1] & (FlagHasRelaySource | FlagHasHearingWeight)) == 0)
            {
                continue;
            }
            keepBuf[k++] = c;
        }
        int[] kept = new int[k];
        Array.Copy(keepBuf, 0, kept, 0, k);
        told = FilterPackedCards(baseInts, baseDoubles, summonOffset, summonCount, kept);
        if (removedFace)
        {
            RecomputeFaceFields(told, personDeaths, faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, nwErr, baseCardReportErrs, kept);
        }
        if (removedRole)
        {
            RecomputeOwnHomeOutRates(told, cardMeta, kept, goodOwnAlibiOut, stayHomeAlibiOut);
        }
        return WithForcedOutings(told, summonCount, routeHeader, personHomes, personDeaths, nwErr, nextIncTok);
    }

    /// <summary>
    /// Batched Maniac `_home_variant` evaluation. `homeNights` (`(-5, nights)` prepended by
    /// Maniac.home_events) is only ever read when profKind == ProfDemon (AlignDemon); good,
    /// minion, and converted columns are bit-identical to the base factor. Filters and
    /// re-infers forced outings for each contest altQuery once across all M variants, then
    /// evaluates only AlignDemon for each variant's base profile, guard subsets, contest
    /// alternatives, and contest guard subsets.
    /// Returned flat buffer layout per variant m (varStride = n * (1 + gSubs + aCount + aCount * gSubs)):
    ///   [0 .. n-1]:                           base Demon column
    ///   [n .. (1 + gSubs)*n - 1]:             base guard_alt Demon columns (gSubs * n)
    ///   [altOff .. altOff + aCount*n - 1]:    contest alt Demon columns (aCount * n)
    ///   [altGuardOff .. varStride - 1]:       contest alt guard_alt Demon columns (aCount * gSubs * n)
    /// </summary>
    public static double[] ComputeManiacVariantsBatch(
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
        int[] altQueries)
    {
        int n = personHomes.Length;
        int mCount = homeNightsList.Length;
        int aCount = altQueries.Length / 2;
        int gCount = guardNights.Length;
        int gSubs = gCount > 0 ? ((1 << gCount) - 1) : 0;
        int varStride = n * (1 + gSubs + aCount + aCount * gSubs);
        double[] result = new double[mCount * varStride];
        if (mCount == 0)
        {
            return result;
        }

        PreparedCards basePrep = PrepareCardsForProfiles(baseInts);
        var minusByAlt = aCount > 0 ? new PackedCardsBuf[aCount] : Array.Empty<PackedCardsBuf>();
        var minusPrep = aCount > 0 ? new PreparedCards[aCount] : Array.Empty<PreparedCards>();

        if (aCount > 0)
        {
            int[] routeHeader = new int[] { n, 0, -1, 0, 0, 0 };
            var keepBuf = new int[baseCardCount];
            bool needFaceCheck = faceShare > 0.0;
            bool hasDynamicOutRate = false;
            for (int c = 0; c < baseCardCount; c++)
            {
                if ((cardMeta[c] & 4) != 0)
                {
                    hasDynamicOutRate = true;
                    break;
                }
            }
            for (int a = 0; a < aCount; a++)
            {
                PackedCardsBuf minus = BuildAltMinusBuf(
                    altQueries[a * 2], altQueries[a * 2 + 1],
                    personHomes, personDeaths, routeHeader,
                    nwErr, goodOwnAlibiOut, stayHomeAlibiOut,
                    faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, baseCardReportErrs, cardMeta,
                    needFaceCheck, hasDynamicOutRate,
                    baseCardCount, summonOffset, summonCount, nextIncTok,
                    baseInts, baseDoubles, cardRemoveMask, cardCursedMask, cardPassers,
                    keepBuf, null, out _);
                minusByAlt[a] = minus;
                minusPrep[a] = PrepareCardsForProfiles(minus.Ints);
            }
        }

        int[] varEv = new int[demonEvents.Length + 2];
        varEv[0] = -5;
        Array.Copy(demonEvents, 0, varEv, 2, demonEvents.Length);

        for (int m = 0; m < mCount; m++)
        {
            varEv[1] = homeNightsList[m];
            int vBase = m * varStride;
            ComputeDemonProfilesInto(
                in basePrep, personHomes, personDeaths, varEv, hasCurse, curseFrom, curseUntil,
                baseInts, baseDoubles, result, vBase);

            int[][] guardEvs = gSubs > 0
                ? BuildGuardEvents(varEv, delayedDemon, guardNights, guardTargets)
                : Array.Empty<int[]>();
            for (int s = 0; s < gSubs; s++)
            {
                ComputeDemonProfilesInto(
                    in basePrep, personHomes, personDeaths, guardEvs[s], hasCurse, curseFrom, curseUntil,
                    baseInts, baseDoubles, result, vBase + (1 + s) * n);
            }

            if (aCount > 0)
            {
                int altOff = vBase + (1 + gSubs) * n;
                int altGuardOff = altOff + aCount * n;
                for (int a = 0; a < aCount; a++)
                {
                    PackedCardsBuf minus = minusByAlt[a];
                    ComputeDemonProfilesInto(
                        in minusPrep[a], personHomes, personDeaths, varEv, hasCurse, curseFrom, curseUntil,
                        minus.Ints, minus.Doubles, result, altOff + a * n);
                    for (int s = 0; s < gSubs; s++)
                    {
                        ComputeDemonProfilesInto(
                            in minusPrep[a], personHomes, personDeaths, guardEvs[s], hasCurse, curseFrom, curseUntil,
                            minus.Ints, minus.Doubles, result, altGuardOff + (a * gSubs + s) * n);
                    }
                }
            }
        }

        return result;
    }

    /// <summary>
    /// Batched sighting-contest evaluation over uncompacted base cards (cards 0..baseCardCount-1,
    /// followed by summonCount summon cards). Eliminates GDScript subset filtering, double packing,
    /// and per-subset boundary round-trips for alt_of, _guard_alt, and outsider_profiles.
    /// cardMeta bits: 1 = affectsFace, 2 = affectsRole, 4 = dynamicOutRate (alibi/refusal without out_rate).
    /// outQueries stride-4: [altIdx, privStart, privCount, isFullPriv], indexing into outPrivCards.
    /// Returned flat buffer layout:
    ///   [0 .. A*n*stride - 1]: alt profiles
    ///   [.. + A*guardSubsets*n]: guard demon columns (guardSubsets = (1&lt;&lt;G)-1 when G&gt;0 else 0)
    ///   [.. + O*n*stride]: outsider profiles
    /// </summary>
    public static double[] ComputeContestBatch(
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
        int[] outPrivCards)
    {
        int n = personHomes.Length;
        int stride = includeConverted ? 4 : 3;
        int aCount = altQueries.Length / 2;
        int oCount = outQueries.Length / 4;
        int gCount = guardNights.Length;
        int gSubs = gCount > 0 ? ((1 << gCount) - 1) : 0;

        int altLen = aCount * n * stride;
        int guardLen = aCount * gSubs * n;
        int outLen = oCount * n * stride;
        double[] result = new double[altLen + guardLen + outLen];

        int[] routeHeader = new int[] { n, 0, -1, 0, 0, 0 };
        var keepBuf = new int[baseCardCount];
        bool needFaceCheck = faceShare > 0.0;
        bool hasDynamicOutRate = false;
        for (int c = 0; c < baseCardCount; c++)
        {
            if ((cardMeta[c] & 4) != 0)
            {
                hasDynamicOutRate = true;
                break;
            }
        }
        var privExcl = new bool[baseCardCount];

        var toldByAlt = new PackedCardsBuf[aCount];
        var minusByAlt = new PackedCardsBuf[aCount];

        // Prebuild guard demon-event arrays once for all alternatives.
        int[][] guardEvs = BuildGuardEvents(demonEvents, delayedDemon, guardNights, guardTargets);

        // Step A: alt profiles + guard subsets.
        for (int a = 0; a < aCount; a++)
        {
            PackedCardsBuf minus = BuildAltMinusBuf(
                altQueries[a * 2], altQueries[a * 2 + 1],
                personHomes, personDeaths, routeHeader,
                nwErr, goodOwnAlibiOut, stayHomeAlibiOut,
                faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, baseCardReportErrs, cardMeta,
                needFaceCheck, hasDynamicOutRate,
                baseCardCount, summonOffset, summonCount, nextIncTok,
                baseInts, baseDoubles, cardRemoveMask, cardCursedMask, cardPassers,
                keepBuf, null, out PackedCardsBuf told);
            toldByAlt[a] = told;
            minusByAlt[a] = minus;

            double[] prof = ProfilesCached(includeConverted, personHomes, personDeaths, demonEvents, hasCurse, curseFrom, curseUntil, minus);
            Array.Copy(prof, 0, result, a * n * stride, n * stride);

            if (gSubs > 0)
            {
                int gBase = altLen + a * gSubs * n;
                for (int s = 0; s < gSubs; s++)
                {
                    double[] gp = ProfilesCached(includeConverted, personHomes, personDeaths, guardEvs[s], hasCurse, curseFrom, curseUntil, minus);
                    int colOff = gBase + s * n;
                    for (int p = 0; p < n; p++)
                    {
                        result[colOff + p] = gp[p * stride + 2];
                    }
                }
            }
        }

        // Step B: outsider profiles (for private cards and/or disproved vouches).
        int outBase = altLen + guardLen;
        for (int o = 0; o < oCount; o++)
        {
            int altIdx = outQueries[o * 4];
            int privStart = outQueries[o * 4 + 1];
            int privCount = outQueries[o * 4 + 2];
            bool isFullPriv = outQueries[o * 4 + 3] != 0;
            for (int pi = 0; pi < privCount; pi++)
            {
                privExcl[outPrivCards[privStart + pi]] = true;
            }
            PackedCardsBuf outBuf;
            if (altIdx >= 0)
            {
                int fullMask = altQueries[altIdx * 2];
                int cursedIdx = altQueries[altIdx * 2 + 1];
                int cursedBit = cursedIdx >= 0 ? (1 << cursedIdx) : 0;
                int k = 0;
                bool removedFace = false;
                bool removedRole = false;
                for (int c = 0; c < baseCardCount; c++)
                {
                    if ((cardRemoveMask[c] & fullMask) != 0 || (cursedBit != 0 && (cardCursedMask[c] & cursedBit) != 0) || privExcl[c]
                        || RoleConstraintsKernel.PassersEvil(cardPassers[c], fullMask, cursedIdx))
                    {
                        int meta = cardMeta[c];
                        if (needFaceCheck && (meta & 1) != 0)
                        {
                            removedFace = true;
                        }
                        if (hasDynamicOutRate && (meta & 2) != 0)
                        {
                            removedRole = true;
                        }
                        continue;
                    }
                    if (baseInts[c * CardStride] == 0 && (baseInts[c * CardStride + 1] & (FlagHasRelaySource | FlagHasHearingWeight)) == 0)
                    {
                        continue;
                    }
                    keepBuf[k++] = c;
                }
                int[] kept = new int[k];
                Array.Copy(keepBuf, 0, kept, 0, k);
                if (isFullPriv)
                {
                    PackedCardsBuf src = minusByAlt[altIdx];
                    int origToldCount = toldByAlt[altIdx].CardCount;
                    int forcedTail = src.CardCount - origToldCount;
                    int total = k + forcedTail + summonCount;
                    int[] dstInts = new int[total * CardStride];
                    double[] dstDoubles = new double[total * 2];
                    for (int i = 0; i < k; i++)
                    {
                        int si = kept[i];
                        Array.Copy(baseInts, si * CardStride, dstInts, i * CardStride, CardStride);
                        dstDoubles[i * 2] = baseDoubles[si * 2];
                        dstDoubles[i * 2 + 1] = baseDoubles[si * 2 + 1];
                    }
                    if (forcedTail > 0)
                    {
                        Array.Copy(src.Ints, origToldCount * CardStride, dstInts, k * CardStride, forcedTail * CardStride);
                        Array.Copy(src.Doubles, origToldCount * 2, dstDoubles, k * 2, forcedTail * 2);
                    }
                    if (summonCount > 0)
                    {
                        Array.Copy(baseInts, summonOffset * CardStride, dstInts, (k + forcedTail) * CardStride, summonCount * CardStride);
                        Array.Copy(baseDoubles, summonOffset * 2, dstDoubles, (k + forcedTail) * 2, summonCount * 2);
                    }
                    outBuf = new PackedCardsBuf(dstInts, dstDoubles, k + forcedTail);
                    if (removedFace || removedRole)
                    {
                        int[] keptExt = new int[k + forcedTail];
                        Array.Copy(kept, 0, keptExt, 0, k);
                        for (int fi = 0; fi < forcedTail; fi++)
                        {
                            keptExt[k + fi] = -1;
                        }
                        if (removedFace)
                        {
                            RecomputeFaceFields(outBuf, personDeaths, faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, nwErr, baseCardReportErrs, keptExt);
                        }
                        if (removedRole)
                        {
                            RecomputeOwnHomeOutRates(outBuf, cardMeta, keptExt, goodOwnAlibiOut, stayHomeAlibiOut);
                        }
                    }
                }
                else
                {
                    PackedCardsBuf toldOut = FilterPackedCards(baseInts, baseDoubles, summonOffset, summonCount, kept);
                    if (removedFace)
                    {
                        RecomputeFaceFields(toldOut, personDeaths, faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, nwErr, baseCardReportErrs, kept);
                    }
                    if (removedRole)
                    {
                        RecomputeOwnHomeOutRates(toldOut, cardMeta, kept, goodOwnAlibiOut, stayHomeAlibiOut);
                    }
                    outBuf = WithForcedOutings(toldOut, summonCount, routeHeader, personHomes, personDeaths, nwErr, nextIncTok);
                }
            }
            else
            {
                int k = 0;
                bool removedFace = false;
                bool removedRole = false;
                for (int c = 0; c < baseCardCount; c++)
                {
                    if (privExcl[c])
                    {
                        int meta = cardMeta[c];
                        if (needFaceCheck && (meta & 1) != 0)
                        {
                            removedFace = true;
                        }
                        if (hasDynamicOutRate && (meta & 2) != 0)
                        {
                            removedRole = true;
                        }
                        continue;
                    }
                    if (baseInts[c * CardStride] == 0 && (baseInts[c * CardStride + 1] & (FlagHasRelaySource | FlagHasHearingWeight)) == 0)
                    {
                        continue;
                    }
                    keepBuf[k++] = c;
                }
                int[] kept = new int[k];
                Array.Copy(keepBuf, 0, kept, 0, k);
                if (isFullPriv)
                {
                    int forcedTail = summonOffset - baseCardCount;
                    int total = k + forcedTail + summonCount;
                    int[] dstInts = new int[total * CardStride];
                    double[] dstDoubles = new double[total * 2];
                    for (int i = 0; i < k; i++)
                    {
                        int si = kept[i];
                        Array.Copy(baseInts, si * CardStride, dstInts, i * CardStride, CardStride);
                        dstDoubles[i * 2] = baseDoubles[si * 2];
                        dstDoubles[i * 2 + 1] = baseDoubles[si * 2 + 1];
                    }
                    if (forcedTail > 0)
                    {
                        Array.Copy(baseInts, baseCardCount * CardStride, dstInts, k * CardStride, forcedTail * CardStride);
                        Array.Copy(baseDoubles, baseCardCount * 2, dstDoubles, k * 2, forcedTail * 2);
                    }
                    if (summonCount > 0)
                    {
                        Array.Copy(baseInts, summonOffset * CardStride, dstInts, (k + forcedTail) * CardStride, summonCount * CardStride);
                        Array.Copy(baseDoubles, summonOffset * 2, dstDoubles, (k + forcedTail) * 2, summonCount * 2);
                    }
                    outBuf = new PackedCardsBuf(dstInts, dstDoubles, k + forcedTail);
                    if (removedFace || removedRole)
                    {
                        int[] keptExt = new int[k + forcedTail];
                        Array.Copy(kept, 0, keptExt, 0, k);
                        for (int fi = 0; fi < forcedTail; fi++)
                        {
                            keptExt[k + fi] = -1;
                        }
                        if (removedFace)
                        {
                            RecomputeFaceFields(outBuf, personDeaths, faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, nwErr, baseCardReportErrs, keptExt);
                        }
                        if (removedRole)
                        {
                            RecomputeOwnHomeOutRates(outBuf, cardMeta, keptExt, goodOwnAlibiOut, stayHomeAlibiOut);
                        }
                    }
                }
                else
                {
                    PackedCardsBuf toldOut = FilterPackedCards(baseInts, baseDoubles, summonOffset, summonCount, kept);
                    if (removedFace)
                    {
                        RecomputeFaceFields(toldOut, personDeaths, faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, nwErr, baseCardReportErrs, kept);
                    }
                    if (removedRole)
                    {
                        RecomputeOwnHomeOutRates(toldOut, cardMeta, kept, goodOwnAlibiOut, stayHomeAlibiOut);
                    }
                    outBuf = WithForcedOutings(toldOut, summonCount, routeHeader, personHomes, personDeaths, nwErr, nextIncTok);
                }
            }
            for (int pi = 0; pi < privCount; pi++)
            {
                privExcl[outPrivCards[privStart + pi]] = false;
            }
            double[] prof = ProfilesCached(includeConverted, personHomes, personDeaths, demonEvents, hasCurse, curseFrom, curseUntil, outBuf);
            Array.Copy(prof, 0, result, outBase + o * n * stride, n * stride);
        }

        return result;
    }

    private static int[][] BuildGuardEvents(int[] demonEvents, bool delayedDemon, int[] guardNights, int[] guardTargets)
    {
        int gCount = guardNights.Length;
        int gSubs = gCount > 0 ? ((1 << gCount) - 1) : 0;
        int[][] guardEvs = gSubs > 0 ? new int[gSubs][] : Array.Empty<int[]>();
        for (int sub = 1; sub <= gSubs; sub++)
        {
            int add = 0;
            for (int j = 0; j < gCount; j++)
            {
                if ((sub & (1 << j)) != 0)
                {
                    add += 2;
                }
            }
            int[] evSub = new int[demonEvents.Length + add];
            Array.Copy(demonEvents, 0, evSub, 0, demonEvents.Length);
            int ep = demonEvents.Length;
            for (int j = 0; j < gCount; j++)
            {
                if ((sub & (1 << j)) != 0)
                {
                    evSub[ep++] = delayedDemon ? -(guardNights[j] + 10) : guardNights[j];
                    evSub[ep++] = guardTargets[j];
                }
            }
            guardEvs[sub - 1] = evSub;
        }
        return guardEvs;
    }

    /// <summary>Whether any card is an alibi or a refusal without an out-rate of its own (cardMeta bit 4).</summary>
    private static bool HasDynamicOutRate(int[] cardMeta, int baseCardCount)
    {
        for (int c = 0; c < baseCardCount; c++)
        {
            if ((cardMeta[c] & 4) != 0)
            {
                return true;
            }
        }
        return false;
    }

    /// <summary>
    /// Shared helper for selecting, filtering, and recomputing face/own-home fields for one
    /// pre- or post-execution Scion-split side (Lantern on #1803).
    /// </summary>
    private static PackedCardsBuf BuildScionSideBuf(
        int execDay,
        bool isPre,
        int[] cardNights,
        int[] cardMeta,
        int baseCardCount,
        int summonCount,
        int[] baseInts,
        double[] baseDoubles,
        int[] personDeaths,
        bool needFaceCheck,
        bool hasDynamicOutRate,
        double faceShare,
        int faceEnds,
        double faceAfterEnd,
        int innocentsMask,
        int[] faceIdleByRole,
        double nwErr,
        double goodOwnAlibiOut,
        double stayHomeAlibiOut,
        double[] baseCardReportErrs,
        int[] keepBuf)
    {
        int k = 0;
        bool removedFace = false;
        bool removedRole = false;
        for (int c = 0; c < baseCardCount; c++)
        {
            int ng = cardNights[c];
            bool keep = ng < 0 || (isPre ? ng < execDay : ng >= execDay);
            if (!keep)
            {
                int meta = cardMeta[c];
                if (needFaceCheck && (meta & 1) != 0)
                {
                    removedFace = true;
                }
                if (hasDynamicOutRate && (meta & 2) != 0)
                {
                    removedRole = true;
                }
                continue;
            }
            if (baseInts[c * CardStride] == 0 && (baseInts[c * CardStride + 1] & (FlagHasRelaySource | FlagHasHearingWeight)) == 0)
            {
                continue;
            }
            keepBuf[k++] = c;
        }
        int[] kept = new int[k];
        Array.Copy(keepBuf, 0, kept, 0, k);
        PackedCardsBuf sideBuf = FilterPackedCards(baseInts, baseDoubles, baseCardCount, summonCount, kept);
        if (removedFace)
        {
            RecomputeFaceFields(sideBuf, personDeaths, faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole, nwErr, baseCardReportErrs, kept);
        }
        if (removedRole)
        {
            RecomputeOwnHomeOutRates(sideBuf, cardMeta, kept, goodOwnAlibiOut, stayHomeAlibiOut);
        }
        return sideBuf;
    }

    /// <summary>
    /// Batched Scion succession split evaluation over uncompacted base cards.
    /// For each execution day d in execDays, builds side 2*d (pre: night &lt; 0 || night &lt; execDay)
    /// and side 2*d+1 (post: night &lt; 0 || night &gt;= execDay), recomputes face/out-rate fields if
    /// needed, evaluates profiles (stride 3, walking demon), optional guard_alt demon columns, and
    /// requested scene crossings.
    /// Returned flat buffer layout:
    ///   [0 .. S*n*3 - 1]: side profiles (S = 2 * execDays.Length)
    ///   [.. + S*gSubs*n]: guard demon columns per side
    ///   [.. + Q*n*cStride]: scene crossings (cStride = hasCurse ? 3 : 2, Q = sceneQueries.Length / 3)
    /// </summary>
    public static double[] ComputeScionSplitsBatch(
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
        int[] sceneQueries)
    {
        int n = personHomes.Length;
        int dCount = execDays.Length;
        int sCount = dCount * 2;
        int[][] guardEvs = BuildGuardEvents(demonEvents, delayedDemon, guardNights, guardTargets);
        int gSubs = guardEvs.Length;
        int qCount = sceneQueries.Length / 3;
        int cStride = hasCurse ? 3 : 2;

        int profLen = sCount * n * 3;
        int guardBase = profLen;
        int guardLen = sCount * gSubs * n;
        int sceneBase = guardBase + guardLen;
        int sceneLen = qCount * n * cStride;
        double[] result = new double[profLen + guardLen + sceneLen];

        bool needFaceCheck = faceShare > 0.0;
        bool hasDynamicOutRate = HasDynamicOutRate(cardMeta, baseCardCount);

        var keepBuf = new int[baseCardCount];
        var sideBufs = new PackedCardsBuf[sCount];
        for (int s = 0; s < sCount; s++)
        {
            int execDay = execDays[s >> 1];
            bool isPre = (s & 1) == 0;
            PackedCardsBuf sideBuf = BuildScionSideBuf(
                execDay, isPre, cardNights, cardMeta, baseCardCount, summonCount,
                baseInts, baseDoubles, personDeaths, needFaceCheck, hasDynamicOutRate,
                faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole,
                nwErr, goodOwnAlibiOut, stayHomeAlibiOut, baseCardReportErrs, keepBuf);
            sideBufs[s] = sideBuf;

            double[] prof = ProfilesCached(false, personHomes, personDeaths, demonEvents, hasCurse, curseFrom, curseUntil, sideBuf);
            Array.Copy(prof, 0, result, s * n * 3, n * 3);

            if (gSubs > 0)
            {
                int gOff = guardBase + s * gSubs * n;
                for (int sub = 0; sub < gSubs; sub++)
                {
                    double[] gp = ProfilesCached(false, personHomes, personDeaths, guardEvs[sub], hasCurse, curseFrom, curseUntil, sideBuf);
                    int colOff = gOff + sub * n;
                    for (int p = 0; p < n; p++)
                    {
                        result[colOff + p] = gp[p * 3 + 2];
                    }
                }
            }
        }

        for (int q = 0; q < qCount; q++)
        {
            int sideIdx = sceneQueries[q * 3];
            int night = sceneQueries[q * 3 + 1];
            int blk = sceneQueries[q * 3 + 2];
            PackedCardsBuf sb = sideBufs[sideIdx];
            double[] rawC = ComputeSceneCrossings(
                night, blk, hasCurse, personHomes, personDeaths, demonEvents,
                hasCurse, curseFrom, curseUntil, sb.Ints, sb.Doubles);
            Array.Copy(rawC, 0, result, sceneBase + q * n * cStride, n * cStride);
        }

        return result;
    }

    /// <summary>
    /// Computes Scion-split side profiles (stride 3, walking demon) only for the requested
    /// dirty (execDay, isPre) sides and only for people whose bit is set in <paramref name="personMask"/>.
    /// Hits SolverContext's full-profile cache when already present; never stores partial masked arrays.
    /// </summary>
    public static double[] ComputeScionSplitProfilesForMask(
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
        int personMask)
    {
        int n = personHomes.Length;
        int sCount = sideExecDays.Length;
        double[] result = new double[sCount * n * 3];
        if (sCount == 0 || personMask == 0)
        {
            return result;
        }
        bool needFaceCheck = faceShare > 0.0;
        bool hasDynamicOutRate = HasDynamicOutRate(cardMeta, baseCardCount);
        var keepBuf = new int[baseCardCount];
        for (int s = 0; s < sCount; s++)
        {
            int execDay = sideExecDays[s];
            bool isPre = sideIsPre[s] != 0;
            PackedCardsBuf sideBuf = BuildScionSideBuf(
                execDay, isPre, cardNights, cardMeta, baseCardCount, summonCount,
                baseInts, baseDoubles, personDeaths, needFaceCheck, hasDynamicOutRate,
                faceShare, faceEnds, faceAfterEnd, innocentsMask, faceIdleByRole,
                nwErr, goodOwnAlibiOut, stayHomeAlibiOut, baseCardReportErrs, keepBuf);
            var key = new SolverContext.ProfileCacheKey(
                false, personHomes, personDeaths, demonEvents,
                hasCurse, curseFrom, curseUntil, sideBuf.Ints, sideBuf.Doubles);
            double[] prof = SolverContext.TryGetLiveProfiles(in key, out double[] cached)
                ? cached
                : ComputeAllProfilesForMask(false, personHomes, personDeaths, demonEvents, hasCurse, curseFrom, curseUntil, sideBuf.Ints, sideBuf.Doubles, personMask);
            Array.Copy(prof, 0, result, s * n * 3, n * 3);
        }
        return result;
    }
}

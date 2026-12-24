/// Result of `PackageManager.checkPermission`.
enum CheckPermissionStatus {
  /// Permission is granted (`PERMISSION_GRANTED = 0`).
  granted(0),

  /// Permission is denied (`PERMISSION_DENIED = -1`).
  denied(-1);

  new(this.code);

  /// Raw Android `PackageManager.PERMISSION_*` code.
  final int code;

  /// Decodes an Android permission check integer [code].
  static CheckPermissionStatus fromCode(int code) =>
      code == 0 ? .granted : .denied;
}

/// Enabled state of an application or component.
enum ComponentEnabledState {
  /// Component uses its manifest default (`COMPONENT_ENABLED_STATE_DEFAULT`).
  stateDefault(0),

  /// Component is explicitly enabled (`COMPONENT_ENABLED_STATE_ENABLED`).
  stateEnabled(1),

  /// Component is explicitly disabled (`COMPONENT_ENABLED_STATE_DISABLED`).
  stateDisabled(2),

  /// Component was disabled by the user (`COMPONENT_ENABLED_STATE_DISABLED_USER`).
  stateDisabledUser(3),

  /// Component is disabled until used (`COMPONENT_ENABLED_STATE_DISABLED_UNTIL_USED`).
  stateDisabledUntilUsed(4);

  new(this.code);

  /// Raw Android `PackageManager.COMPONENT_ENABLED_STATE_*` code.
  final int code;

  /// Decodes an Android enabled-state integer [code], or `null` if unknown.
  static ComponentEnabledState? fromCode(int code) => switch (code) {
    0 => .stateDefault,
    1 => .stateEnabled,
    2 => .stateDisabled,
    3 => .stateDisabledUser,
    4 => .stateDisabledUntilUsed,
    _ => null,
  };
}

/// Result of `PackageManager.checkSignatures`.
enum SignatureCheckResult {
  /// All signatures match (`SIGNATURE_MATCH = 0`).
  match(0),

  /// Neither package is signed (`SIGNATURE_NEITHER_SIGNED = 1`).
  neitherSigned(1),

  /// First package is not signed (`SIGNATURE_FIRST_NOT_SIGNED = -1`).
  firstNotSigned(-1),

  /// Second package is not signed (`SIGNATURE_SECOND_NOT_SIGNED = -2`).
  secondNotSigned(-2),

  /// Signatures do not match (`SIGNATURE_NO_MATCH = -3`).
  noMatch(-3),

  /// One or both packages were not found (`SIGNATURE_UNKNOWN_PACKAGE = -4`).
  unknownPackage(-4);

  new(this.code);

  /// Raw Android `PackageManager.SIGNATURE_*` code.
  final int code;

  /// Decodes an Android signature check integer [code].
  static SignatureCheckResult fromCode(int code) => switch (code) {
    0 => .match,
    1 => .neitherSigned,
    -1 => .firstNotSigned,
    -2 => .secondNotSigned,
    -3 => .noMatch,
    _ => .unknownPackage,
  };
}

/// Drawable resource type requested for an activity.
enum ActivityResourceType { banner, icon, logo }

/// Base protection level of a permission (`PermissionInfo.getProtection`).
enum ProtectionLevel {
  normal(0),
  dangerous(1),
  signature(2),
  signatureOrSystem(3),
  internal(4);

  new(this.code);

  final int code;

  static ProtectionLevel? fromCode(int? code) => switch (code) {
    0 => .normal,
    1 => .dangerous,
    2 => .signature,
    3 => .signatureOrSystem,
    4 => .internal,
    _ => null,
  };
}

/// Hardware input feature bit flags on `ConfigurationInfo.reqInputFeatures`.
enum ConfigInputFeatures { hardKeyboard, fiveWayNav }

/// Preferred keyboard type on `ConfigurationInfo.reqKeyboardType`.
enum PreferredKeyboardType {
  undefined(0),
  noKeys(1),
  qwerty(2),
  twelveKey(3);

  new(this.code);

  final int code;

  static PreferredKeyboardType fromCode(int? code) => switch (code) {
    1 => .noKeys,
    2 => .qwerty,
    3 => .twelveKey,
    _ => .undefined,
  };
}

/// Navigation availability on `ConfigurationInfo.reqNavigation`.
enum NavigationAvailability {
  undefined(0),
  noNav(1),
  dPad(2),
  trackball(3),
  wheel(4);

  new(this.code);

  final int code;

  static NavigationAvailability fromCode(int? code) => switch (code) {
    1 => .noNav,
    2 => .dPad,
    3 => .trackball,
    4 => .wheel,
    _ => .undefined,
  };
}

/// Required touchscreen type on `ConfigurationInfo.reqTouchScreen`.
enum ConfigTouchScreen {
  undefined(0),
  noTouch(1),
  stylus(2),
  finger(3);

  new(this.code);

  final int code;

  static ConfigTouchScreen fromCode(int? code) => switch (code) {
    1 => .noTouch,
    2 => .stylus,
    3 => .finger,
    _ => .undefined,
  };
}

/// Preferred installation location (`PackageInfo.installLocation`).
enum AndroidInstallLocation {
  unspecified(-1),
  auto(0),
  internalOnly(1),
  preferExternal(2);

  new(this.code);

  final int code;

  static AndroidInstallLocation fromCode(int? code) => switch (code) {
    0 => .auto,
    1 => .internalOnly,
    2 => .preferExternal,
    _ => .unspecified,
  };
}

/// Activity launch mode (`ActivityInfo.launchMode`).
enum LaunchMode {
  multiple(0),
  singleTop(1),
  singleTask(2),
  singleInstance(3),
  singleInstancePerTask(4);

  new(this.code);

  final int code;

  static LaunchMode fromCode(int? code) => switch (code) {
    1 => .singleTop,
    2 => .singleTask,
    3 => .singleInstance,
    4 => .singleInstancePerTask,
    _ => .multiple,
  };
}

/// Activity document launch mode (`ActivityInfo.documentLaunchMode`).
enum DocumentLaunchMode {
  none(0),
  intoExisting(1),
  always(2),
  never(3);

  new(this.code);

  final int code;

  static DocumentLaunchMode fromCode(int? code) => switch (code) {
    1 => .intoExisting,
    2 => .always,
    3 => .never,
    _ => .none,
  };
}

/// Activity persistable mode (`ActivityInfo.persistableMode`).
enum PersistableMode {
  rootOnly(0),
  never(1),
  acrossReboots(2);

  new(this.code);

  final int code;

  static PersistableMode fromCode(int? code) => switch (code) {
    1 => .never,
    2 => .acrossReboots,
    _ => .rootOnly,
  };
}

/// Activity color mode (`ActivityInfo.colorMode`).
enum ColorMode {
  defaultColor(0),
  wideColorGamut(1),
  hdr(2);

  new(this.code);

  final int code;

  static ColorMode fromCode(int? code) => switch (code) {
    1 => .wideColorGamut,
    2 => .hdr,
    _ => .defaultColor,
  };
}

/// Activity screen orientation (`ActivityInfo.screenOrientation`).
enum ScreenOrientation {
  unset(-2),
  unspecified(-1),
  landscape(0),
  portrait(1),
  user(2),
  behind(3),
  sensor(4),
  noSensor(5),
  sensorLandscape(6),
  sensorPortrait(7),
  reverseLandscape(8),
  reversePortrait(9),
  fullSensor(10),
  userLandscape(11),
  userPortrait(12),
  fullUser(13),
  locked(14);

  new(this.code);

  final int code;

  static ScreenOrientation fromCode(int? code) => switch (code) {
    -2 => .unset,
    -1 => .unspecified,
    0 => .landscape,
    1 => .portrait,
    2 => .user,
    3 => .behind,
    4 => .sensor,
    5 => .noSensor,
    6 => .sensorLandscape,
    7 => .sensorPortrait,
    8 => .reverseLandscape,
    9 => .reversePortrait,
    10 => .fullSensor,
    11 => .userLandscape,
    12 => .userPortrait,
    13 => .fullUser,
    14 => .locked,
    _ => .unspecified,
  };
}

/// Soft input visibility state masked from `ActivityInfo.softInputMode`.
enum SoftInputState {
  unspecified(0),
  unchanged(1),
  hidden(2),
  alwaysHidden(3),
  visible(4),
  alwaysVisible(5);

  new(this.code);

  final int code;

  static SoftInputState fromSoftInputMode(int? softInputMode) {
    if (softInputMode == null) return .unspecified;
    return switch (softInputMode & 0x0f) {
      1 => .unchanged,
      2 => .hidden,
      3 => .alwaysHidden,
      4 => .visible,
      5 => .alwaysVisible,
      _ => .unspecified,
    };
  }
}

/// Verification result passed to `PackageManager.verifyPendingInstall`.
enum VerificationCode {
  allow(1),
  reject(-1);

  new(this.code);

  final int code;
}

/// Bitmap compression format used when encoding Android drawables.
enum BitmapCompressFormat {
  jpeg(0),
  png(1),
  webp(2),
  webpLossy(3),
  webpLossless(4);

  new(this.code);

  final int code;
}

/// Signing certificate encoding passed to `hasSigningCertificate`.
enum CertificateType {
  /// Raw X.509 certificate bytes (`CERT_INPUT_RAW_X509 = 0`).
  rawX509(0),

  /// SHA-256 digest of the certificate (`CERT_INPUT_SHA256 = 1`).
  sha256(1);

  new(this.code);

  final int code;
}

/// Restricted permission whitelist flags (Android 10+ / API 29+).
enum PermissionWhitelistFlag {
  /// `FLAG_PERMISSION_WHITELIST_SYSTEM = 0x1`
  system(0x1),

  /// `FLAG_PERMISSION_WHITELIST_UPGRADE = 0x2`
  upgrade(0x2),

  /// `FLAG_PERMISSION_WHITELIST_INSTALLER = 0x4`
  installer(0x4);

  new(this.bit);

  final int bit;
}

/// APK checksum algorithm bit flags for `PackageManager.requestChecksums`
/// (Android 12+ / API 31+).
enum ChecksumType {
  /// `Checksum.TYPE_WHOLE_MERKLE_ROOT_4K_SHA256 = 0x00000001`
  wholeMerkleRoot4kSha256(0x00000001),

  /// `Checksum.TYPE_WHOLE_MD5 = 0x00000002`
  wholeMd5(0x00000002),

  /// `Checksum.TYPE_WHOLE_SHA1 = 0x00000004`
  wholeSha1(0x00000004),

  /// `Checksum.TYPE_WHOLE_SHA256 = 0x00000008`
  wholeSha256(0x00000008),

  /// `Checksum.TYPE_WHOLE_SHA512 = 0x00000010`
  wholeSha512(0x00000010),

  /// `Checksum.TYPE_PARTIAL_MERKLE_ROOT_1M_SHA256 = 0x00000020`
  partialMerkleRoot1mSha256(0x00000020),

  /// `Checksum.TYPE_PARTIAL_MERKLE_ROOT_1M_SHA512 = 0x00000040`
  partialMerkleRoot1mSha512(0x00000040);

  new(this.bit);

  final int bit;

  /// Resolves an Android `Checksum.TYPE_*` bit to its enum value, if known.
  static ChecksumType? fromBit(int bit) => switch (bit) {
    0x00000001 => .wholeMerkleRoot4kSha256,
    0x00000002 => .wholeMd5,
    0x00000004 => .wholeSha1,
    0x00000008 => .wholeSha256,
    0x00000010 => .wholeSha512,
    0x00000020 => .partialMerkleRoot1mSha256,
    0x00000040 => .partialMerkleRoot1mSha512,
    _ => null,
  };
}

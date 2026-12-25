{
  # Firefox 161 in NixOS 26.11 contains ML-KEM and ML-DSA support. Lock them
  # on globally so the settings cover
  # both existing and newly-created profiles.
  PostQuantumKeyAgreementEnabled = true;
  CNSA2KeyAgreementEnabled = true;

  # PostQuantumKeyAgreementEnabled covers hybrid X25519 + ML-KEM-768 for
  # TLS, HTTP/3, and WebRTC. ML-DSA authentication is newer and currently
  # exposed as a preference rather than a dedicated enterprise policy.
  Preferences."security.tls.enable_mldsa" = {
    Value = true;
    Status = "locked";
  };
}

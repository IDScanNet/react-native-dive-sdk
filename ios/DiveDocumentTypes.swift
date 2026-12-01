import Foundation

/// Normalises `configuration["documentTypes"][].type` before it reaches `DIVESDK`.
///
/// The iOS SDK accepts the IDScan canonical names (`DL`, `IC`, `Passport`,
/// `PassportCard`, `GreenCard`, `InternationalId`, `EmploymentAuthorization`)
/// and does not validate them, so an unknown value is silently ignored.
/// The wrapper still supports the legacy `ID` value, which historically meant
/// "driver's license" — it is rewritten to `DL` here so that configs written
/// against older wrapper versions keep working on iOS.
enum DiveDocumentTypes {
  private static let aliases: [String: String] = [
    "ID": "DL",
  ]

  static func normalize(_ configuration: [String: Any]) -> [String: Any] {
    guard let documents = configuration["documentTypes"] as? [[String: Any]] else {
      return configuration
    }

    var normalized = configuration
    normalized["documentTypes"] = documents.map { document -> [String: Any] in
      guard
        let type = document["type"] as? String,
        let canonical = aliases[type]
      else {
        return document
      }
      var copy = document
      copy["type"] = canonical
      return copy
    }
    return normalized
  }
}

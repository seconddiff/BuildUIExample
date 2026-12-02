/// The steps of creating a quiz. Open it with `.details`, presented with
/// `CreateQuizFeature.newDraft`, so its screens share one draft.
public enum CreateQuizRoute: Hashable, Sendable {
    case details
    case questions
}

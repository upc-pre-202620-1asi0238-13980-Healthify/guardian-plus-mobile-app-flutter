class ForgotPasswordState {
  final bool isLoading;
  final String? errorMessage;

  const ForgotPasswordState({this.isLoading = false, this.errorMessage});

  static const _unset = Object();

  ForgotPasswordState copyWith({
    bool? isLoading,
    Object? errorMessage = _unset,
  }) {
    return ForgotPasswordState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}

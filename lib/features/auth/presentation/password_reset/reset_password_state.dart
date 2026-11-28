class ResetPasswordState {
  final bool isPasswordHidden;
  final bool isLoading;
  final String? errorMessage;

  const ResetPasswordState({
    this.isPasswordHidden = true,
    this.isLoading = false,
    this.errorMessage,
  });

  static const _unset = Object();

  ResetPasswordState copyWith({
    bool? isPasswordHidden,
    bool? isLoading,
    Object? errorMessage = _unset,
  }) {
    return ResetPasswordState(
      isPasswordHidden: isPasswordHidden ?? this.isPasswordHidden,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}

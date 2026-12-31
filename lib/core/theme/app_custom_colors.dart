import 'package:material_ui/material_ui.dart';

/// Extensión de tema para colores semánticos de feedback y superficies auxiliares.
@immutable
class AppCustomColors extends ThemeExtension<AppCustomColors> {
  const AppCustomColors({
    required this.feedbackSuccess,
    required this.feedbackSuccessBg,
    required this.feedbackWarning,
    required this.feedbackWarningBg,
    required this.feedbackError,
    required this.feedbackErrorBg,
    required this.feedbackInfo,
    required this.feedbackInfoBg,
    required this.borderSubtle,
    required this.bgTertiary,
  });

  final Color feedbackSuccess;
  final Color feedbackSuccessBg;
  final Color feedbackWarning;
  final Color feedbackWarningBg;
  final Color feedbackError;
  final Color feedbackErrorBg;
  final Color feedbackInfo;
  final Color feedbackInfoBg;
  final Color borderSubtle;
  final Color bgTertiary;

  @override
  AppCustomColors copyWith({
    Color? feedbackSuccess,
    Color? feedbackSuccessBg,
    Color? feedbackWarning,
    Color? feedbackWarningBg,
    Color? feedbackError,
    Color? feedbackErrorBg,
    Color? feedbackInfo,
    Color? feedbackInfoBg,
    Color? borderSubtle,
    Color? bgTertiary,
  }) {
    return AppCustomColors(
      feedbackSuccess: feedbackSuccess ?? this.feedbackSuccess,
      feedbackSuccessBg: feedbackSuccessBg ?? this.feedbackSuccessBg,
      feedbackWarning: feedbackWarning ?? this.feedbackWarning,
      feedbackWarningBg: feedbackWarningBg ?? this.feedbackWarningBg,
      feedbackError: feedbackError ?? this.feedbackError,
      feedbackErrorBg: feedbackErrorBg ?? this.feedbackErrorBg,
      feedbackInfo: feedbackInfo ?? this.feedbackInfo,
      feedbackInfoBg: feedbackInfoBg ?? this.feedbackInfoBg,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      bgTertiary: bgTertiary ?? this.bgTertiary,
    );
  }

  @override
  AppCustomColors lerp(ThemeExtension<AppCustomColors>? other, double t) {
    if (other is! AppCustomColors) return this;
    return AppCustomColors(
      feedbackSuccess: Color.lerp(feedbackSuccess, other.feedbackSuccess, t)!,
      feedbackSuccessBg: Color.lerp(
        feedbackSuccessBg,
        other.feedbackSuccessBg,
        t,
      )!,
      feedbackWarning: Color.lerp(feedbackWarning, other.feedbackWarning, t)!,
      feedbackWarningBg: Color.lerp(
        feedbackWarningBg,
        other.feedbackWarningBg,
        t,
      )!,
      feedbackError: Color.lerp(feedbackError, other.feedbackError, t)!,
      feedbackErrorBg: Color.lerp(feedbackErrorBg, other.feedbackErrorBg, t)!,
      feedbackInfo: Color.lerp(feedbackInfo, other.feedbackInfo, t)!,
      feedbackInfoBg: Color.lerp(feedbackInfoBg, other.feedbackInfoBg, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      bgTertiary: Color.lerp(bgTertiary, other.bgTertiary, t)!,
    );
  }
}

/// Acceso directo a [AppCustomColors] desde el contexto.
extension AppCustomColorsContext on BuildContext {
  AppCustomColors get customColors =>
      Theme.of(this).extension<AppCustomColors>()!;
}

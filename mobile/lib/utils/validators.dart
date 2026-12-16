import "package:flutter/material.dart";
import "context_ext.dart";

class Validators {
  static FormFieldValidator<String> email(BuildContext c) => (v) {
        final s = v?.trim() ?? "";
        if (s.isEmpty) return c.t.emailRequired;
        final ok = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$").hasMatch(s);
        return ok ? null : c.t.emailInvalid;
      };

  static FormFieldValidator<String> password(BuildContext c, {int min = 6}) => (v) {
        final s = v ?? "";
        if (s.isEmpty) return c.t.passwordRequired;
        return s.length < min ? c.t.passwordTooShort(min) : null;
      };

  static FormFieldValidator<String> required(BuildContext c) => (v) =>
      (v == null || v.trim().isEmpty) ? c.t.fieldRequired : null;

  static FormFieldValidator<String> positiveInt(BuildContext c) => (v) {
        final n = int.tryParse(v?.trim() ?? "");
        if (n == null) return c.t.numberInvalid;
        return n > 0 ? null : c.t.numberMustBePositive;
      };

  static FormFieldValidator<String> nonNegativeInt(BuildContext c) => (v) {
        final n = int.tryParse(v?.trim() ?? "");
        if (n == null) return c.t.numberInvalid;
        return n >= 0 ? null : c.t.numberMustBeNonNegative;
      };
}
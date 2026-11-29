using System.Text.RegularExpressions;

namespace BusinessLogic;

/// <summary>
/// Input rules shared by every service, so a patient, a companion, a guarantor and a user account are all
/// checked the same way. The UI blocks the same characters while typing; these checks are the safety net.
/// </summary>
public static class InputRules
{
    /// <summary>Contact numbers are exactly this many digits.</summary>
    public const int ContactNumberLength = 11;

    // A name starts with a letter, then allows letters, spaces and . ' - only.
    // "Ma. Cristina Dela Cruz-Reyes Jr." and "O'Brien" pass; a digit never does.
    private static readonly Regex NamePattern =
        new(@"^\p{L}[\p{L}\p{M} .'’\-]*$", RegexOptions.Compiled);

    // ---------- Contact number ----------

    public static bool IsValidContactNumber(string? value)
    {
        var v = value?.Trim();
        return v is { Length: ContactNumberLength } && v.All(char.IsAsciiDigit);
    }

    /// <summary>Required contact number: exactly 11 digits. Returns the trimmed value.</summary>
    public static string RequireContactNumber(string? value, string label)
    {
        var v = value?.Trim();
        if (string.IsNullOrEmpty(v))
            throw new ValidationException($"{label} is required.", label);
        if (!IsValidContactNumber(v))
            throw new ValidationException(
                $"{label} must be exactly {ContactNumberLength} digits (numbers only, no spaces or symbols).", label);
        return v;
    }

    /// <summary>Optional contact number: empty becomes null, anything else must be exactly 11 digits.</summary>
    public static string? OptionalContactNumber(string? value, string label) =>
        string.IsNullOrWhiteSpace(value) ? null : RequireContactNumber(value, label);

    // ---------- Person name ----------

    public static bool IsValidPersonName(string? value)
    {
        var v = value?.Trim();
        return !string.IsNullOrEmpty(v) && NamePattern.IsMatch(v);
    }

    /// <summary>Required name: letters, spaces, hyphens, apostrophes and periods only (no numbers).</summary>
    public static string RequirePersonName(string? value, string label, int maxLength = 100)
    {
        var v = value?.Trim();
        if (string.IsNullOrEmpty(v))
            throw new ValidationException($"{label} is required.", label);
        if (v.Length > maxLength)
            throw new ValidationException($"{label} must be {maxLength} characters or fewer.", label);
        if (!NamePattern.IsMatch(v))
            throw new ValidationException(
                $"{label} can only contain letters, spaces, hyphens, apostrophes and periods. Numbers and other symbols are not allowed.",
                label);
        return v;
    }

    /// <summary>Optional name: empty becomes null, anything else follows the name rule.</summary>
    public static string? OptionalPersonName(string? value, string label, int maxLength = 100) =>
        string.IsNullOrWhiteSpace(value) ? null : RequirePersonName(value, label, maxLength);
}

using System.Data;

namespace Model;

/// <summary>Everything the receipt print layout needs, loaded from the database.</summary>
public class ReceiptData
{
    public int PaymentID { get; set; }
    public string? ReceiptNo { get; set; }
    public DateTime? PaymentDate { get; set; }
    public string? PatientName { get; set; }
    public string? BillNo { get; set; }
    public string? AdmissionNo { get; set; }
    public decimal Amount { get; set; }
    public string? Method { get; set; }
    public string? ReferenceNo { get; set; }
    public decimal TotalAmount { get; set; }
    public decimal BalanceAfter { get; set; }
    public string? ReceivedBy { get; set; }
}

/// <summary>Everything the billing statement print layout needs.</summary>
public class StatementData
{
    public Bill Bill { get; set; } = new();
    public Admission Admission { get; set; } = new();
    public Patient? Patient { get; set; }
    public DataTable Items { get; set; } = new();
    public DataTable Payments { get; set; } = new();
}

/// <summary>The final patient record shown after discharge. It doubles as the discharge form with proof of payment.</summary>
public class DischargeRecord
{
    public Admission Admission { get; set; } = new();
    public Bill? Bill { get; set; }
    public DataTable Charges { get; set; } = new();
    public DataTable Payments { get; set; } = new();

    /// <summary>The promissory agreement, when the patient left with an unpaid balance.</summary>
    public DischargeAgreement? Agreement { get; set; }

    /// <summary>Receipt number of the latest posted payment (the proof of payment), or null.</summary>
    public string? LastReceiptNo { get; set; }

    public bool IsFullyPaid => Bill != null && Bill.Status == BillStatus.Paid && Bill.Balance <= 0m;

    /// <summary>One line for the discharge form that says whether the patient has paid.</summary>
    public string PaymentStatement
    {
        get
        {
            // English text with fixed number and date formats, whatever the language of the computer.
            var culture = System.Globalization.CultureInfo.InvariantCulture;

            if (Bill == null)
                return "No bill was generated for this admission.";
            if (IsFullyPaid)
                return string.IsNullOrWhiteSpace(LastReceiptNo)
                    ? "PAID IN FULL. No balance remains."
                    : $"PAID IN FULL. No balance remains. Last receipt: {LastReceiptNo}.";

            var balance = Bill.Balance.ToString("N2", culture);
            if (Agreement != null)
            {
                var due = Agreement.PromisedPayDate.ToString("MMMM d, yyyy", culture);
                return $"UNPAID BALANCE of PHP {balance} under a promissory agreement, to be paid on or before {due}.";
            }
            return $"UNPAID BALANCE of PHP {balance}.";
        }
    }
}

/// <summary>Result of checking whether an admission can be discharged now.</summary>
public record DischargeCheck(bool CanDischarge, string Message);

/// <summary>The four numbers for the dashboard.</summary>
public class DashboardCounts
{
    public int ActiveAdmissions { get; set; }
    public int AvailableRooms { get; set; }
    public int UnpaidBills { get; set; }
    public decimal TodaysCollections { get; set; }
}

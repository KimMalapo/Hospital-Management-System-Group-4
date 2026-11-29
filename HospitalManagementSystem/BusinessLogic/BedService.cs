using BusinessLogic.Repositories;
using Model;

namespace BusinessLogic;

/// <summary>
/// The beds of a room. Every room automatically has one bed per unit of capacity (Bed-1, Bed-2, ...),
/// all Available until a patient is admitted into one. Nobody has to create beds by hand, and the list says
/// which bed each patient is in so doctors, nurses and staff can all see it.
/// The bed names match the ones the admission screen already uses.
/// </summary>
public class BedService : ServiceBase
{
    private readonly AdmissionRepository _admissions;
    private readonly RoomService _rooms;

    public BedService(string connectionString) : base(connectionString)
    {
        _admissions = new AdmissionRepository(connectionString);
        _rooms = new RoomService(connectionString);
    }

    /// <summary>Name of the nth bed of a room (1-based): "Bed-1", "Bed-2", ...</summary>
    public static string Label(int number) => $"Bed-{number}";

    /// <summary>The bed names of a room with this capacity.</summary>
    public static List<string> LabelsFor(int capacity) =>
        Enumerable.Range(1, Math.Max(1, capacity)).Select(Label).ToList();

    /// <summary>
    /// Builds the bed list of a room from its capacity and the patients currently in it.
    /// A patient admitted before beds were numbered still uses up a bed, so they take the first free one.
    /// </summary>
    public static List<BedInfo> BuildBeds(string roomNo, int capacity, IEnumerable<RoomBedAssignment> occupants)
    {
        var beds = LabelsFor(capacity)
            .Select(label => new BedInfo { RoomNo = roomNo, BedNo = label })
            .ToList();

        var withoutBed = new List<RoomBedAssignment>();
        foreach (var occupant in occupants)
        {
            var bed = beds.Find(b => string.Equals(b.BedNo, occupant.BedNo?.Trim(), StringComparison.OrdinalIgnoreCase));
            if (bed == null)
                withoutBed.Add(occupant);
            else
                Fill(bed, occupant);
        }

        foreach (var occupant in withoutBed)
        {
            var free = beds.Find(b => !b.IsOccupied);
            if (free == null) break;
            Fill(free, occupant);
        }

        return beds;
    }

    private static void Fill(BedInfo bed, RoomBedAssignment occupant)
    {
        bed.IsOccupied = true;
        bed.PatientID = occupant.PatientID;
        bed.PatientName = occupant.PatientName;
        bed.AdmissionID = occupant.AdmissionID;
        bed.AdmissionNo = occupant.AdmissionNo;
    }

    /// <summary>Every bed of the room with its status and, when occupied, the patient in it.</summary>
    public List<BedInfo> GetBeds(string? roomNo)
    {
        var room = RequireText(roomNo, "Room", 20);

        return Run("BedService.GetBeds", () =>
        {
            var table = _rooms.GetById(room);
            if (table.Rows.Count == 0)
                throw new ValidationException($"Room '{room}' was not found.", "Room");

            var capacity = RowReader.Int(table.Rows[0], "Capacity");
            return BuildBeds(room, capacity, _admissions.GetActiveBedsByRoom(room));
        });
    }

    /// <summary>Only the beds that are free right now.</summary>
    public List<BedInfo> GetAvailableBeds(string? roomNo) =>
        GetBeds(roomNo).Where(b => !b.IsOccupied).ToList();

    /// <summary>
    /// Checks that the bed belongs to the room and is free. Returns the bed name to save.
    /// Throws a ValidationException that names the bed or the patient in it.
    /// </summary>
    public string RequireAvailableBed(string? roomNo, string? bedNo)
    {
        var room = RequireText(roomNo, "Room", 20);
        var bed = RequireText(bedNo, "Bed", 20);

        var beds = GetBeds(room);
        var match = beds.Find(b => string.Equals(b.BedNo, bed, StringComparison.OrdinalIgnoreCase));

        if (match == null)
            throw new ValidationException(
                $"'{bed}' is not a bed of room {room}. Choose one of: {string.Join(", ", beds.Select(b => b.BedNo))}.", "Bed");

        if (match.IsOccupied)
            throw new ValidationException(
                $"{match.BedNo} of room {room} is already occupied by {match.PatientName}. Choose an available bed.", "Bed");

        return match.BedNo;
    }
}

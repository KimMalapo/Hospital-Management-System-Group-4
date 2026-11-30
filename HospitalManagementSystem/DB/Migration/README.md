# Database migration 001 – schema support for the new features

## Run it on your existing database

1. Open `Migration_001_SchemaSupport.sql` in SQL Server Management Studio.
2. Select your database (for example `HospitalDB`) in the toolbar.
3. Press **Execute**. No SQLCMD mode is needed.

It keeps every existing row, never drops anything, and can be run again at any time. The last two result grids
show the row counts and the hospital name. A brand-new database does not need it: publish the DB project (it contains
the same tables and ends with `Seed\Seed_Core.sql`).

## Acceptance criteria → what was done

| Criterion | Where |
|---|---|
| Users have a `Role` (Admin/Staff) that defaults to Staff | `tblUsers.Role`, default `Staff` (also allows Doctor and Nurse, which the app already uses) |
| `Beds` table, new beds default to `Available`, Admissions store the BedID | `tblBeds` (`Status` default `Available`), `tblAdmissions.BedID` |
| Patients: complete information, `IsUnknown` flag, temporary ID | `MiddleName`, `CivilStatus`, `BloodType`, `Allergies`, existing `IsUnknownPatient`, and `TempID` (computed, e.g. `TMP-000012`) |
| `Companions` table (Family, Friend, Other + specify) | `tblCompanions` (`Relation` + `RelationOther`, required when Other) |
| Admissions store `AppointedNurseID` and typed `Symptoms`; records kept after discharge | `AppointedNurseID` (same value as `NurseUserID`), `Symptoms`; no delete anywhere, discharge only changes `Status` |
| Doctors have a `Specialty`; `AdmissionDoctors` allows several specialists | already existed: `tblUsers.Specialty`, `tblAdmissionDoctors` |
| Services store the `NurseID` | `tblAdmissionCharges.NurseID` (set automatically when a nurse records the charge) |
| Tables for Diagnoses, Medications, RoomTransfers, DischargeAgreements, DischargeRecords, MedicalCertificates | new: `tblDiagnoses`, `tblDischargeRecords`; already existed: `tblMedications`, `tblRoomTransfers`, `tblDischargeAgreements`, `tblMedicalCertificates` |
| Settings store the `HospitalName` | `tblSettings` (key `HospitalName`), `SettingsService`, and `Config.GetHospitalInfo()` now prefers it |
| One script, existing database, no data loss, re-runnable | `Migration_001_SchemaSupport.sql` |
| Seed data (accounts, beds, hospital name) | end of the script / `Seed\Seed_Core.sql` |

## Behaviour added to the procedures

* **Admit** picks the bed (the chosen one, or the first free one), marks it `Occupied`, stores `BedID`, and writes the companion and the diagnosis.
* **Transfer** frees the old bed and takes the new one. **Discharge** frees the bed and writes a row in `tblDischargeRecords`.
* **Rooms** create or adjust the room's beds whenever a room is created or its capacity changes.

## Seeded accounts

All use the password `Hospital@123`: `admin@hospital.com`, `neurologist@hospital.com`, `gynecologist@hospital.com`,
`generalist@hospital.com`, `nurse1@hospital.com`, `nurse2@hospital.com`, `staff@hospital.com`.
Change or delete them before real use. Existing accounts are never overwritten.

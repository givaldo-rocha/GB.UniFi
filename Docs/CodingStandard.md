## CS-014 — Local Variables vs Class Properties

### Rule

Inside PowerShell classes, local variables shall never reuse the name of an existing property, even if the only difference is capitalization.

### Incorrect

```powershell
$endTime
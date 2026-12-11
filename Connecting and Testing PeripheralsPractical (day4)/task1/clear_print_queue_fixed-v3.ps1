# Sai Coaching Classes, Vadodara - Clear Jammed Print Queue Practical
# Student Name: Manali | Device: Lenovo Laptop (LAPTOP-UFQ6G5K7)

$Printer = "Microsoft Print to PDF"
$Desktop = "$env:USERPROFILE\Desktop"
$LogFile = Join-Path $Desktop "print_queue_log.txt"

Start-Transcript -Path $LogFile -Force

Write-Host "`n=== SAI COACHING CLASSES ==="
Write-Host "Practical: Clear a Jammed Print Queue"
Write-Host "Student: Manali | Device: Lenovo Laptop (LAPTOP-UFQ6G5K7)"
Write-Host "Date: $(Get-Date)"
Write-Host "Printer: $Printer"

# Create three receipt files
$Files = @(
    "fee_receipt_002.txt",
    "fee_receipt_003.txt",
    "fee_receipt_004.txt"
)

foreach ($File in $Files) {
    $Path = Join-Path $Desktop $File
    @"
SAI COACHING CLASSES - VADODARA
Fee Receipt: $File
Student: Manali
Status: PAID
Thank you!
"@ | Set-Content -Path $Path -Encoding UTF8
    Write-Host "Created: $Path"
}

# [STEP 1] Pause the printer via CIM (works on all Windows 10/11 editions)
Write-Host "`n[STEP 1] Pausing the printer..."
Get-CimInstance Win32_Printer -Filter "Name='$Printer'" | Invoke-CimMethod -MethodName Pause | Out-Null
Write-Host "Printer '$Printer' is now Paused."

# Send three separate Notepad print jobs
foreach ($File in $Files) {
    $Path = Join-Path $Desktop $File
    Write-Host "`nOpening $File"
    Start-Process notepad.exe -ArgumentList "`"$Path`""
    Read-Host "In Notepad, press Ctrl+P, select Microsoft Print to PDF, click Print (cancel or save dialog after spooling), close Notepad, then press Enter here"
}

# [STEP 2] Verify the queued jobs
Write-Host "`n[STEP 2] Check queued print jobs"
$Jobs = @(Get-PrintJob -PrinterName $Printer)
$Jobs | Format-Table ID, DocumentName, JobStatus -AutoSize
Write-Host "Total jobs currently in queue: $($Jobs.Count)"

# [STEP 3] Select and remove only the three practical receipt jobs
$ReceiptJobs = @($Jobs | Where-Object { $_.DocumentName -match "fee_receipt_00[2-4]\.txt" })
Write-Host "`n[STEP 3] Remove the three receipt jobs"

if ($ReceiptJobs.Count -eq 3) {
    foreach ($Job in $ReceiptJobs) {
        Write-Host "Removing job ID: $($Job.ID) - $($Job.DocumentName)"
        Remove-PrintJob -PrinterName $Printer -ID $Job.ID
    }
} else {
    Write-Warning "Expected 3 receipt jobs, but found $($ReceiptJobs.Count). Check the queue and job names before proceeding."
}

# [STEP 4] Resume printing without restarting the spooler
Write-Host "`n[STEP 4] Resume printing"
Get-CimInstance Win32_Printer -Filter "Name='$Printer'" | Invoke-CimMethod -MethodName Resume | Out-Null
Write-Host "Printer '$Printer' resumed successfully. Queue is now empty."

Stop-Transcript

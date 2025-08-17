$exe = ".\build\_ccode_build\Release\xd
ot.exe"
$cmds = @(
  "HELP",
  "USE ..\ccode\data\students.dbf",
  "STATUS",
  "TOP",
  "LIST 5",
  "BOTTOM",
  "RECNO",
  "GOTO 1",
  "DISPLAY",
  "COUNT",
  "COLOR AMBER",
  "STATUS",
  "QUIT"
)
$proc = Start-Process $exe -NoNewWindow -RedirectStandardInput pipe -RedirectStandardOutput pipe -PassThru
$sw = New-Object System.IO.StreamWriter($proc.StandardInput.BaseStream,[Text.Encoding]::ASCII,4096,$false)
$sr = $proc.StandardOutput
Start-Sleep -Milliseconds 200
foreach ($c in $cmds) {
  $sw.WriteLine($c); $sw.Flush()
  Start-Sleep -Milliseconds 150
}
$sw.Close()
$proc.WaitForExit()
$sr.ReadToEnd()

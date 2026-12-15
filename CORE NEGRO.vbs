' CORE NEGRO - lanzador sin ventana negra
Option Explicit
Dim sh, fso, dir, f, ultimo, u, cmd, code, ts, q, entrada, enlace, p1, p2
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
q = Chr(34)
dir = fso.GetParentFolderName(WScript.ScriptFullName)
f = dir & "\ultimo_usuario.txt"
ultimo = ""
If fso.FileExists(f) Then
  Set ts = fso.OpenTextFile(f, 1)
  If Not ts.AtEndOfStream Then ultimo = Trim(ts.ReadLine)
  ts.Close
End If

entrada = InputBox("Usuario de TikTok (sin @) o enlace del directo:" & vbCrLf & vbCrLf & _
  "Teclas en el directo:" & vbCrLf & _
  "  G = grabar / parar" & vbCrLf & _
  "  L = volver al en vivo" & vbCrLf & _
  "  R = ver retraso" & vbCrLf & _
  "  Q = cerrar", "CORE NEGRO", ultimo)
entrada = Trim(entrada)
If entrada = "" Then WScript.Quit
enlace = ""
If InStr(LCase(entrada), "tiktok.com") > 0 Then
  ' Es un enlace: limpiarlo
  enlace = entrada
  p1 = InStr(LCase(enlace), "http")
  If p1 > 1 Then enlace = Mid(enlace, p1)
  If p1 = 0 Then enlace = "https://" & enlace
  p1 = InStr(enlace, " ")
  If p1 > 0 Then enlace = Left(enlace, p1 - 1)
  p1 = InStr(enlace, "?")
  If p1 > 0 Then enlace = Left(enlace, p1 - 1)
  ' sacar el usuario del enlace si viene (/@usuario/...)
  u = "directo"
  p1 = InStr(enlace, "/@")
  If p1 > 0 Then
    u = Mid(enlace, p1 + 2)
    p2 = InStr(u, "/")
    If p2 > 0 Then u = Left(u, p2 - 1)
    ' enlace de perfil sin /live => agregar /live
    If InStr(LCase(enlace), "/live") = 0 Then enlace = "https://www.tiktok.com/@" & u & "/live"
  End If
Else
  u = Replace(Replace(entrada, "@", ""), " ", "")
End If
If u = "" Then u = "directo"

Set ts = fso.CreateTextFile(f, True)
ts.WriteLine entrada
ts.Close

cmd = "cmd /c " & q & q & dir & "\motor.bat" & q & " " & q & u & q & " " & q & enlace & q & q
code = sh.Run(cmd, 0, True)

If code = 2 Then
  Dim txt, ef, motivo
  txt = ""
  ef = dir & "\ultimo_error.txt"
  If fso.FileExists(ef) Then
    Set ts = fso.OpenTextFile(ef, 1)
    If Not ts.AtEndOfStream Then txt = ts.ReadAll
    ts.Close
  End If
  If InStr(txt, "not currently live") > 0 Then
    motivo = "TikTok dice que @" & u & " NO esta en vivo ahora mismo." & vbCrLf & vbCrLf & _
      "Revisa que el usuario sea el @ exacto (no el nombre visible) y que el directo siga activo."
  ElseIf InStr(txt, "404") > 0 Or InStr(LCase(txt), "not found") > 0 Or InStr(LCase(txt), "unable to find") > 0 Then
    motivo = "No existe la cuenta @" & u & ". Revisa como se escribe."
  ElseIf InStr(LCase(txt), "login") > 0 Or InStr(LCase(txt), "age-restricted") > 0 Or InStr(LCase(txt), "age restricted") > 0 Then
    motivo = "Este directo pide iniciar sesion o es solo para mayores de edad."
  Else
    motivo = "No se pudo abrir @" & u & "." & vbCrLf & vbCrLf & "Detalle: " & Trim(txt)
  End If
  MsgBox motivo, 48, "CORE NEGRO"
ElseIf code = 3 Then
  MsgBox "Falta mpv o yt-dlp." & vbCrLf & vbCrLf & "Abre instalar.bat (en la misma carpeta) para instalarlos.", 16, "CORE NEGRO"
End If

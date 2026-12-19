# Бүх текстийг монгол хэл рүү шилжүүлнэ. app хавтас дотроос ажиллуул.
if (-not (Test-Path "lib\main.dart")) {
  Write-Host "Алдаа: энэ скриптийг app хавтас дотор (lib хавтастай ижил газар) ажиллуулна уу." -ForegroundColor Red
  exit 1
}
$utf8 = New-Object System.Text.UTF8Encoding($false)
$data = @'

lib/main.dart|||title: 'Birthday Gift'|||title: 'Төрсөн өдрийн бэлэг'
lib/api.dart|||'No gift found with that code.'|||'Ийм кодтой бэлэг олдсонгүй.'
lib/api.dart|||'Server error (|||'Серверийн алдаа (
lib/api.dart|||'Could not create the gift (|||'Бэлэг үүсгэж чадсангүй (
lib/steps/final_step.dart|||'HAPPY\nBIRTHDAY'|||'ТӨРСӨН\nӨДРИЙН МЭНД'
lib/steps/final_step.dart|||serif(44, Palette.cream, h: 1.1)|||serif(36, Palette.cream, h: 1.15)
lib/steps/final_step.dart|||Made with love, just for you —|||Чамд зориулж хайраар бэлтгэв —
lib/steps/final_step.dart|||Text('↻  Replay'|||Text('↻  Дахин үзэх'
lib/steps/final_step.dart|||Say thanks|||Баярлалаа
lib/steps/intro_steps.dart|||'Your birthday surprise\nstarts here'|||'Төрсөн өдрийн\nсюрприз эндээс эхэлнэ'
lib/steps/intro_steps.dart|||serif(30, Palette.pink, h: 1.25)|||serif(26, Palette.pink, h: 1.3)
lib/steps/intro_steps.dart|||'tap the heart'|||'зүрх дээр дарна уу'
lib/steps/intro_steps.dart|||It's your birthday!\nYay!!!|||Төрсөн өдрийн мэнд!\nЙаа!!!
lib/steps/intro_steps.dart|||"it's officially your day"|||"өнөөдөр бол чиний өдөр"
lib/steps/intro_steps.dart|||'Happy\nBirthday,'|||'Төрсөн өдрийн\nмэнд хүргэе,'
lib/steps/intro_steps.dart|||serif(46, Palette.ink, h: 1.1)|||serif(36, Palette.ink, h: 1.15)
lib/steps/intro_steps.dart|||serif(64, Colors.white, h: 1.1)|||serif(52, Colors.white, h: 1.1)
lib/steps/intro_steps.dart|||and somehow you keep getting better|||жил ирэх тусам улам гайхалтай болж байна
lib/steps/intro_steps.dart|||and somehow you are $age already|||чи одоо $age нас хүрчихлээ
lib/steps/intro_steps.dart|||Let's go|||Явцгаая
lib/steps/balloon_step.dart|||Text('Pop the balloons|||Text('Бөмбөлөг хагалаарай
lib/steps/balloon_step.dart|||'That’s every reason. (And there are many more.)'|||'Бүх шалтгаан энд байна. (Гэхдээ бүр олон байгаа.)'
lib/steps/balloon_step.dart|||'$left ${left == 1 ? 'reason is' : 'reasons are'} waiting inside. One pop at a time.'|||'Дотор нь $left шалтгаан хүлээж байна. Нэг нэгээр нь хагал.'
lib/steps/balloon_step.dart|||REASON NO. |||ШАЛТГААН № 
lib/steps/balloon_step.dart|||'Next  →'|||'Дараах  →'
lib/steps/cake_step.dart|||Tap anywhere to light the candles|||Лаа асаахын тулд дурын газар дарна уу
lib/steps/cake_step.dart|||Make a wish… then tap to blow|||Хүслээ бодоод… дараа нь үлээхийн тулд дар
lib/steps/cake_step.dart|||Cake first. Obviously.|||Эхлээд бялуу. Мэдээж!
lib/steps/cake_step.dart|||'Next  →'|||'Дараах  →'
lib/steps/memory_steps.dart|||Remember these?|||Санаж байна уу?
lib/steps/memory_steps.dart|||swipe through|||шудраад үзээрэй
lib/steps/memory_steps.dart|||Keep going|||Үргэлжлүүл
lib/steps/memory_steps.dart|||A little note|||Бяцхан захидал
lib/steps/memory_steps.dart|||Dear ${widget.name},|||Хайрт ${widget.name},
lib/steps/memory_steps.dart|||'Continue  →'|||'Үргэлжлүүл  →'
lib/screens/home_screen.dart|||Text('Birthday Gift', style: serif(38, Colors.white))|||Text('Төрсөн өдрийн\nбэлэг', textAlign: TextAlign.center, style: serif(34, Colors.white, h: 1.15))
lib/screens/home_screen.dart|||The surprise they’ll open again and again|||Дахин дахин нээх дуртай бэлэг
lib/screens/home_screen.dart|||glassField('Gift code', hint: 'e.g. k3x9a2m')|||glassField('Бэлгийн код', hint: 'жишээ нь k3x9a2m')
lib/screens/home_screen.dart|||'Open gift'|||'Бэлгээ нээх'
lib/screens/home_screen.dart|||'Create a gift'|||'Бэлэг бэлдэх'
lib/screens/home_screen.dart|||Watch demo|||Үзүүлэн үзэх
lib/screens/home_screen.dart|||'Cannot reach the server. Is the backend running?'|||'Сервертэй холбогдож чадсангүй. Backend ажиллаж байна уу?'
lib/screens/create_screen.dart|||'Please fill in both names.'|||'Хоёр нэрийг заавал бөглөнө үү.'
lib/screens/create_screen.dart|||'Cannot reach the server. Is the backend running?'|||'Сервертэй холбогдож чадсангүй. Backend ажиллаж байна уу?'
lib/screens/create_screen.dart|||Gift created|||Бэлэг бэлэн боллоо
lib/screens/create_screen.dart|||Share this code with ${gift.recipientName}:|||Энэ кодыг илгээнэ үү — ${gift.recipientName}:
lib/screens/create_screen.dart|||Your birthday surprise is ready! Open the Birthday Gift app and enter code:|||Таны төрсөн өдрийн бэлэг бэлэн боллоо! Бэлгийн аппыг нээгээд энэ кодыг оруулна уу:
lib/screens/create_screen.dart|||'Copied to clipboard'|||'Хуулагдлаа'
lib/screens/create_screen.dart|||Text('Copy')|||Text('Хуулах')
lib/screens/create_screen.dart|||Text('Preview')|||Text('Урьдчилан харах')
lib/screens/create_screen.dart|||Text('Done')|||Text('Болсон')
lib/screens/create_screen.dart|||Text('Create a gift'|||Text('Бэлэг бэлдэх'
lib/screens/create_screen.dart|||'Who is it for?', hint: 'Alex'|||'Хэнд зориулах вэ?', hint: 'Алтанзул'
lib/screens/create_screen.dart|||'From', hint: 'Emma'|||'Хэнээс', hint: 'Чамд хайртай хүн'
lib/screens/create_screen.dart|||'Turning (optional)'|||'Хэдэн нас хүрч байна (заавал биш)'
lib/screens/create_screen.dart|||Reasons they’re loved|||Чамайг хайрлах шалтгаанууд
lib/screens/create_screen.dart|||Each one hides inside a balloon.|||Тус бүр бөмбөлөг дотор нуугдана.
lib/screens/create_screen.dart|||'Reason ${i + 1}'|||'Шалтгаан ${i + 1}'
lib/screens/create_screen.dart|||'Add another'|||'Дахин нэмэх'
lib/screens/create_screen.dart|||_section('Photos |||_section('Зургууд 
lib/screens/create_screen.dart|||Up to $_maxPhotos memories.|||Хамгийн ихдээ $_maxPhotos дурсамж.
lib/screens/create_screen.dart|||_section('Your letter |||_section('Таны захидал 
lib/screens/create_screen.dart|||Optional, but it’s the part they’ll reread.|||Заавал биш, гэхдээ хамгийн олон дахин уншигддаг хэсэг.
lib/screens/create_screen.dart|||'Write from the heart…'|||'Зүрх сэтгэлээсээ бичээрэй…'
lib/screens/create_screen.dart|||Create gift|||Бэлэг үүсгэх
'@
$done = 0
foreach ($line in ($data -split "`r?`n")) {
  if (-not $line.Trim()) { continue }
  $p = $line -split '\|\|\|'
  if ($p.Count -ne 3) { continue }
  $path = Join-Path (Get-Location) ($p[0] -replace '/', '\')
  if (-not (Test-Path $path)) { Write-Host "Файл олдсонгүй: $($p[0])" -ForegroundColor Yellow; continue }
  $txt = [IO.File]::ReadAllText($path)
  if ($txt.Contains($p[1])) {
    [IO.File]::WriteAllText($path, $txt.Replace($p[1], $p[2]), $utf8)
    $done++
  } else {
    Write-Host "Алгассан (өмнө нь солигдсон байж магадгүй): $($p[0])  ->  $($p[1])" -ForegroundColor DarkGray
  }
}
Write-Host "Дууслаа: $done өөрчлөлт хийгдлээ." -ForegroundColor Green

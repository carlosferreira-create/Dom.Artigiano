Add-Type -AssemblyName System.Drawing

$src = 'C:\Users\erwca\OneDrive\Documentos\Projeto Padrão\assets\img'
$files = Get-ChildItem -LiteralPath $src -Filter '*.jpg'

foreach ($f in $files) {
    $img = [System.Drawing.Image]::FromFile($f.FullName)
    $w = $img.Width
    $h = $img.Height
    $img.Dispose()
    
    $name = $f.BaseName
    if ($name -like 'showroom-*') { $max = 1600 }
    elseif ($name -like 'bridao-*') { $max = 1200 }
    elseif ($name -like 'exotico-*') { $max = 1000 }
    elseif ($name -like 'couro-*-base') { $max = 1000 }
    elseif ($name -like 'modelo-*') { $max = 800 }
    elseif ($name -like 'acabamento-*') { $max = 1000 }
    elseif ($name -like 'vira-*') { $max = 1000 }
    elseif ($name -like 'solado-*') { $max = 1000 }
    elseif ($name -like 'eva-*') { $max = 1000 }
    elseif ($name -like 'material-*') { $max = 1600 }
    elseif ($name -like 'tradicao-*') { $max = 1600 }
    else { $max = 1600 }
    
    if ($w -gt $max -or $h -gt $max) {
        $ratio = [math]::Min($max/$w, $max/$h)
        $nw = [int]($w * $ratio)
        $nh = [int]($h * $ratio)
    } else {
        $nw = $w; $nh = $h
    }
    
    $origImg = [System.Drawing.Image]::FromFile($f.FullName)
    $bmp = New-Object System.Drawing.Bitmap($nw, $nh)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($origImg, 0, 0, $nw, $nh)
    $g.Dispose()
    $origImg.Dispose()
    
    $encoder = [System.Drawing.Imaging.Encoder]::Quality
    $params = New-Object System.Drawing.Imaging.EncoderParameters(1)
    $params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter($encoder, 80L)
    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    
    $tmp = $f.FullName + '.tmp'
    $bmp.Save($tmp, $codec, $params)
    $bmp.Dispose()
    
    Move-Item -LiteralPath $tmp -Destination $f.FullName -Force
    $kb = [math]::Round((Get-Item -LiteralPath $f.FullName).Length/1024,1)
    Write-Host "$($f.Name): ${w}x${h} -> ${nw}x${nh} = ${kb}KB"
}
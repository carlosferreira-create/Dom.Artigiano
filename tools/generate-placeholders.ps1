$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root 'assets\img'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding($false)
$script:assetCount = 0

function Get-CodeLabel([string]$code, [string]$label) {
    return $label
}

function New-Asset {
    param(
        [Parameter(Mandatory=$true)][string]$Name,
        [Parameter(Mandatory=$true)][int]$Width,
        [Parameter(Mandatory=$true)][int]$Height,
        [Parameter(Mandatory=$true)][string]$Code,
        [Parameter(Mandatory=$true)][string]$Label,
        [Parameter(Mandatory=$true)][string]$Body,
        [string]$Bg1 = '#E8E1D6',
        [string]$Bg2 = '#D6CBBB',
        [string]$Defs = '',
        [double]$GrainOpacity = 0.26,
        [string]$TextColor = '#161616',
        [double]$TextOpacity = 0.4
    )

    $script:assetCount++
    $seed = (($script:assetCount * 37) % 97) + 3

    $monoOpen = '<g filter="url(#mono)">'
    $monoClose = '</g>'

    $svg = @"
<svg xmlns="http://www.w3.org/2000/svg" width="$Width" height="$Height" viewBox="0 0 $Width $Height">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="$Bg1"/>
      <stop offset=".54" stop-color="$Bg2"/>
      <stop offset="1" stop-color="$Bg1"/>
    </linearGradient>
    <radialGradient id="glow" cx=".28" cy=".2" r=".9">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity=".34"/>
      <stop offset=".7" stop-color="#FFFFFF" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="shade" x1="0" y1="0" x2=".8" y2="1">
      <stop offset="0" stop-color="#111111" stop-opacity="0"/>
      <stop offset="1" stop-color="#111111" stop-opacity=".2"/>
    </linearGradient>
    <filter id="grain" x="0" y="0" width="100%" height="100%">
      <feTurbulence type="fractalNoise" baseFrequency=".82" numOctaves="3" seed="$seed" result="noise"/>
      <feColorMatrix in="noise" type="saturate" values="0"/>
      <feComponentTransfer>
        <feFuncA type="linear" slope=".36"/>
      </feComponentTransfer>
    </filter>
    <filter id="soft" x="-40%" y="-40%" width="180%" height="180%">
      <feGaussianBlur stdDeviation="20"/>
    </filter>
    <filter id="softSmall" x="-40%" y="-40%" width="180%" height="180%">
      <feGaussianBlur stdDeviation="5"/>
    </filter>
    <filter id="mono" x="-5%" y="-5%" width="110%" height="110%">
      <feColorMatrix type="saturate" values="0"/>
    </filter>
    $Defs
  </defs>
  $monoOpen
  <rect width="$Width" height="$Height" fill="url(#bg)"/>
  <rect width="$Width" height="$Height" fill="url(#glow)"/>
  $Body
  <rect width="$Width" height="$Height" fill="url(#shade)" opacity=".72"/>
  <rect width="$Width" height="$Height" filter="url(#grain)" opacity="$GrainOpacity"/>
  $monoClose
  <g opacity="$TextOpacity" fill="$TextColor" font-family="Arial, Helvetica, sans-serif">
    <line x1="48" y1="$($Height - 62)" x2="$($Width - 48)" y2="$($Height - 62)" stroke="$TextColor" stroke-opacity=".28"/>
    <text x="48" y="$($Height - 34)" font-size="13" letter-spacing="2.6">$(Get-CodeLabel $Code $Label)</text>
    <text x="$($Width - 48)" y="$($Height - 34)" font-size="13" letter-spacing="2.6" text-anchor="end">DOM ARTIGIANO</text>
  </g>
</svg>
"@
    [System.IO.File]::WriteAllText((Join-Path $outDir "$Name.svg"), $svg, $utf8)
}

function ShoeMarkup {
    param(
        [double]$X = 0,
        [double]$Y = 0,
        [double]$Scale = 1,
        [string]$Fill = '#6F685F',
        [string]$Sole = '#39342F',
        [string]$Detail = '#403A34',
        [string]$Model = 'loafer',
        [double]$Rotate = 0,
        [double]$Opacity = 1,
        [string]$Shadow = '#1A1714'
    )

    $markup = "<g transform=""translate($X $Y) rotate($Rotate) scale($Scale)"" opacity=""$Opacity"">"
    $markup += "<ellipse cx=""430"" cy=""390"" rx=""330"" ry=""25"" fill=""$Shadow"" opacity="".16"" filter=""url(#soft)""/>"

    if ($Model -eq 'chelsea') {
        $markup += "<path d=""M154 304 L163 129 C205 116 270 120 315 139 L330 299 C272 281 210 289 154 304 Z"" fill=""$Fill""/>"
        $markup += "<path d=""M299 148 L323 155 L330 294 L305 289 Z"" fill=""$Detail"" opacity="".6""/>"
        $markup += "<path d=""M308 151 L312 286"" stroke=""$Fill"" stroke-width=""2"" opacity="".45""/>"
        $markup += "<path d=""M174 126 C180 112 190 101 202 96"" stroke=""$Detail"" stroke-width=""7"" fill=""none"" stroke-linecap=""round""/>"
    }

    $markup += "<path d=""M128 346 C121 330 123 306 134 284 C147 258 170 239 198 234 C222 230 243 241 258 254 C281 273 305 286 338 296 C398 315 466 318 529 324 C600 330 675 337 716 348 C724 350 728 357 724 361 L716 366 L150 366 C139 364 131 357 128 346 Z"" fill=""$Fill""/>"
    $markup += "<path d=""M149 286 C161 268 181 255 202 251 C220 248 236 257 246 269 C228 280 203 292 177 303 C163 300 154 294 149 286 Z"" fill=""$Detail"" opacity="".72""/>"
    $markup += "<path d=""M115 342 C155 353 221 358 310 361 C450 366 604 362 715 352 C739 350 752 356 750 365 C748 374 731 380 706 382 C552 392 291 388 159 380 C126 378 110 366 110 355 C110 347 112 341 115 342 Z"" fill=""$Sole""/>"
    $markup += "<path d=""M128 344 C230 355 514 359 734 344"" fill=""none"" stroke=""$Detail"" stroke-opacity="".34"" stroke-width=""2""/>"
    $markup += "<path d=""M143 327 C156 289 173 265 197 251"" fill=""none"" stroke=""$Detail"" stroke-opacity="".35"" stroke-width=""2""/>"

    switch ($Model) {
        'loafer' {
            $markup += "<path d=""M260 278 C310 296 355 307 398 313 L396 329 C347 322 300 308 252 288 Z"" fill=""$Detail"" opacity="".5""/>"
            $markup += "<path d=""M306 292 C334 302 361 309 387 313"" fill=""none"" stroke=""$Fill"" stroke-width=""3"" opacity="".65""/>"
        }
        'derby' {
            $markup += "<path d=""M274 266 L353 298 M289 258 L367 288 M304 274 L383 303 M323 287 L400 311"" stroke=""$Detail"" stroke-width=""4"" stroke-linecap=""round"" opacity="".8""/>"
            foreach ($pair in @(@(274,274),@(292,291),@(315,304),@(341,313))) {
                $markup += "<circle cx=""$($pair[0])"" cy=""$($pair[1])"" r=""4"" fill=""$Fill"" stroke=""$Detail"" stroke-width=""2""/>"
            }
        }
        'oxford' {
            $markup += "<path d=""M273 265 L350 296 M291 258 L368 286 M310 274 L388 302 M330 288 L406 310"" stroke=""$Detail"" stroke-width=""3.5"" stroke-linecap=""round"" opacity="".8""/>"
            $markup += "<path d=""M588 330 C618 334 650 337 674 342"" fill=""none"" stroke=""$Detail"" stroke-width=""2"" opacity="".4""/>"
            $markup += "<path d=""M591 331 C620 347 668 355 714 350"" fill=""none"" stroke=""$Detail"" stroke-width=""1.4"" opacity="".26""/>"
        }
        'wholecut' {
            $markup += "<path d=""M232 265 C310 308 430 329 594 340"" fill=""none"" stroke=""#FFFFFF"" stroke-opacity="".16"" stroke-width=""12"" stroke-linecap=""round""/>"
            $markup += "<path d=""M566 320 C616 326 666 333 704 342"" fill=""none"" stroke=""$Detail"" stroke-opacity="".24"" stroke-width=""1.6""/>"
        }
        'monkstrap' {
            $markup += "<path d=""M255 276 C300 292 340 303 387 309 L390 325 C342 318 300 305 251 288 Z"" fill=""$Detail"" opacity="".62""/>"
            $markup += "<path d=""M287 292 C330 304 366 313 401 317 L403 330 C361 326 321 316 283 303 Z"" fill=""$Detail"" opacity="".5""/>"
            $markup += "<rect x=""338"" y=""294"" width=""30"" height=""16"" rx=""4"" fill=""none"" stroke=""#C9BBA5"" stroke-width=""3""/>"
            $markup += "<rect x=""341"" y=""278"" width=""24"" height=""13"" rx=""4"" fill=""none"" stroke=""#C9BBA5"" stroke-width=""2.5"" opacity="".75""/>"
        }
        'chelsea' {
            $markup += "<path d=""M286 170 L314 181 L321 291 L294 283 Z"" fill=""$Detail"" opacity="".44""/>"
            $markup += "<path d=""M296 181 L305 283 M306 184 L314 286"" stroke=""$Detail"" stroke-width=""1.5"" opacity="".5""/>"
            $markup += "<path d=""M171 126 C230 113 274 118 311 135"" fill=""none"" stroke=""$Detail"" stroke-width=""2"" opacity="".3""/>"
        }
    }

    $markup += "</g>"
    return $markup
}

function TopShoeMarkup {
    param(
        [double]$X = 0,
        [double]$Y = 0,
        [double]$Scale = 1,
        [string]$Fill = '#6F685F',
        [string]$Detail = '#3E3933',
        [string]$Bridao = 'none',
        [double]$Rotate = 0
    )
    $markup = "<g transform=""translate($X $Y) rotate($Rotate) scale($Scale)"">"
    $markup += "<ellipse cx=""500"" cy=""1150"" rx=""235"" ry=""32"" fill=""#181512"" opacity="".16"" filter=""url(#soft)""/>"
    $markup += "<path d=""M500 1125 C 421 1125 371 1062 368 982 C 366 915 405 846 412 770 C 418 695 383 622 380 543 C 376 439 423 339 500 292 C 577 339 624 439 620 543 C 617 622 582 695 588 770 C 595 846 634 915 632 982 C 629 1062 579 1125 500 1125 Z"" fill=""$Fill""/>"
    $markup += "<path d=""M500 411 C 438 411 401 466 403 529 C 405 588 438 623 500 623 C 562 623 595 588 597 529 C 599 466 562 411 500 411 Z"" fill=""$Detail"" opacity="".34""/>"
    $markup += "<path d=""M500 319 C 548 349 579 412 581 486"" fill=""none"" stroke=""#FFFFFF"" stroke-opacity="".16"" stroke-width=""10"" stroke-linecap=""round""/>"
    $markup += "<path d=""M402 693 C 458 716 542 716 598 693"" fill=""none"" stroke=""$Detail"" stroke-width=""2"" opacity="".35""/>"

    switch ($Bridao) {
        'minimalista' {
            $markup += "<path d=""M392 558 C 446 576 554 576 608 558"" fill=""none"" stroke=""#B7AEA0"" stroke-width=""9"" stroke-linecap=""round""/>"
            $markup += "<rect x=""477"" y=""556"" width=""46"" height=""18"" rx=""8"" fill=""none"" stroke=""#D6CCBC"" stroke-width=""3""/>"
        }
        'horsebit' {
            $markup += "<path d=""M386 560 C 444 585 556 585 614 560"" fill=""none"" stroke=""#B7AEA0"" stroke-width=""10"" stroke-linecap=""round""/>"
            $markup += "<circle cx=""473"" cy=""570"" r=""22"" fill=""none"" stroke=""#D6CCBC"" stroke-width=""4""/>"
            $markup += "<circle cx=""527"" cy=""570"" r=""22"" fill=""none"" stroke=""#D6CCBC"" stroke-width=""4""/>"
            $markup += "<path d=""M473 548 L527 548 M473 592 L527 592"" stroke=""#D6CCBC"" stroke-width=""3""/>"
        }
        'tassel' {
            $markup += "<path d=""M416 548 C 449 566 551 566 584 548"" fill=""none"" stroke=""$Detail"" stroke-width=""8"" stroke-linecap=""round""/>"
            $markup += "<path d=""M466 569 C 457 621 445 654 434 681 M534 569 C 543 621 555 654 566 681"" fill=""none"" stroke=""$Detail"" stroke-width=""4""/>"
            $markup += "<path d=""M423 676 C 432 664 446 663 453 675 C 458 685 445 698 434 705 C 424 696 418 687 423 676 Z M577 676 C 586 664 600 663 607 675 C 612 685 599 698 588 705 C 578 696 572 687 577 676 Z"" fill=""$Detail"" opacity="".8""/>"
        }
    }
    $markup += "</g>"
    return $markup
}

# ---------------------------------------------------------------------------
# HERO
# ---------------------------------------------------------------------------
$heroBody = @"
<g opacity=".86">
  <path d="M1680 110 C1950 250 2140 530 2170 870 C2190 1100 2050 1220 1830 1230 C1600 1240 1470 1080 1500 880 C1530 680 1420 520 1300 400 C1190 300 1260 140 1430 90 C1510 66 1600 74 1680 110 Z" fill="#3D3833" opacity=".35" filter="url(#soft)"/>
  <path d="M1910 170 C2110 370 2230 650 2180 930" fill="none" stroke="#B49A7A" stroke-width="2" opacity=".38"/>
  <path d="M990 915 C1140 830 1350 830 1520 900 C1660 958 1780 1090 1840 1280 L860 1280 C860 1160 900 1000 990 915 Z" fill="#2E2A26" opacity=".28" filter="url(#soft)"/>
  <ellipse cx="1320" cy="1280" rx="620" ry="80" fill="#161311" opacity=".3" filter="url(#soft)"/>
</g>
$(ShoeMarkup -X 860 -Y 760 -Scale 1.9 -Fill '#4B453F' -Sole '#2A2622' -Detail '#25211D' -Model 'wholecut' -Rotate -3 -Opacity 0.6)
<g opacity=".3" fill="none" stroke="#D6C6AE" stroke-width="1">
  <path d="M130 245 L130 430 M130 245 L315 245 M130 430 L315 430 M315 245 L315 430"/>
  <path d="M138 253 L307 422 M307 253 L138 422"/>
</g>
"@
New-Asset -Name 'hero-desktop' -Width 2560 -Height 1440 -Code '01' -Label 'HERO DESKTOP' -Body $heroBody -Bg1 '#7D7367' -Bg2 '#4A443D' -GrainOpacity .2 -TextColor '#F5F5F5' -TextOpacity .3

$heroMobileBody = @"
<ellipse cx="540" cy="1600" rx="640" ry="300" fill="#2A2622" opacity=".3" filter="url(#soft)"/>
<path d="M930 180 C1110 380 1170 650 1090 900 C1020 1120 850 1180 730 1050 C610 920 680 760 610 620 C540 470 560 290 690 210 C770 160 870 135 930 180 Z" fill="#3D3833" opacity=".32" filter="url(#soft)"/>
<path d="M150 780 C300 700 510 714 660 806 C790 886 862 1040 860 1260 L90 1260 C90 1112 90 850 150 780 Z" fill="#302C27" opacity=".24" filter="url(#soft)"/>
$(ShoeMarkup -X 25 -Y 980 -Scale 1.28 -Fill '#4C4640' -Sole '#292521' -Detail '#221F1B' -Model 'monkstrap' -Rotate -6 -Opacity 0.55)
<g opacity=".26" fill="none" stroke="#D6C6AE" stroke-width="1">
  <path d="M120 340 L120 500 M120 340 L280 340 M120 500 L280 500"/>
  <path d="M790 1450 C840 1360 930 1320 1010 1340"/>
</g>
"@
New-Asset -Name 'hero-mobile' -Width 1080 -Height 1920 -Code '02' -Label 'HERO MOBILE' -Body $heroMobileBody -Bg1 '#796F63' -Bg2 '#413B35' -GrainOpacity .2 -TextColor '#F5F5F5' -TextOpacity .28

# ---------------------------------------------------------------------------
# TRADICAO
# ---------------------------------------------------------------------------
$traditionBody = @"
<rect x="0" y="1240" width="1600" height="760" fill="#B7A994" opacity=".28"/>
<rect x="0" y="1240" width="1600" height="5" fill="#6D5D4A" opacity=".35"/>
<ellipse cx="840" cy="1350" rx="560" ry="110" fill="#5E5244" opacity=".14" filter="url(#soft)"/>
$(ShoeMarkup -X 330 -Y 1020 -Scale 1.15 -Fill '#6E655B' -Sole '#3D3731' -Detail '#443E37' -Model 'oxford' -Rotate -4)
<g transform="translate(1090 350)" opacity=".75">
  <path d="M0 490 C40 300 95 150 200 40 C282 -46 390 -18 405 92 C420 210 336 300 280 390 C224 480 234 600 166 680 C100 758 -12 698 -4 590 C0 544 0 518 0 490 Z" fill="#8D8171"/>
  <path d="M35 486 C66 332 122 200 208 92 C260 24 326 20 350 70 C378 128 324 222 260 310 C196 398 174 484 128 570" fill="none" stroke="#5E5448" stroke-width="3" opacity=".45"/>
  <path d="M273 510 L417 565" stroke="#4B4238" stroke-width="12" stroke-linecap="round"/>
  <path d="M381 545 L484 610" stroke="#9F907B" stroke-width="4" stroke-linecap="round"/>
</g>
<g transform="translate(180 250)" fill="none" stroke="#5C5145" stroke-width="3" opacity=".55">
  <path d="M0 690 L190 540 L310 690"/>
  <circle cx="90" cy="610" r="42"/>
  <circle cx="90" cy="610" r="20"/>
  <path d="M187 566 L248 493 M206 584 L267 511"/>
  <path d="M270 535 C360 490 430 500 480 540"/>
</g>
<g transform="translate(520 240)" opacity=".38">
  <rect x="0" y="70" width="260" height="16" rx="8" fill="#4E463D"/>
  <rect x="24" y="86" width="12" height="150" rx="6" fill="#4E463D"/>
  <rect x="224" y="86" width="12" height="150" rx="6" fill="#4E463D"/>
  <path d="M130 0 L150 94 L110 94 Z" fill="#4E463D"/>
  <ellipse cx="130" cy="94" rx="70" ry="18" fill="#6E6254"/>
</g>
<g opacity=".4" fill="#6A5C4B">
  <circle cx="1320" cy="1240" r="58"/>
  <circle cx="1320" cy="1240" r="40" fill="#C8B9A5"/>
  <circle cx="1320" cy="1240" r="12"/>
  <path d="M1320 1182 C1450 1190 1470 1320 1360 1348" fill="none" stroke="#6A5C4B" stroke-width="4"/>
</g>
<g opacity=".24" fill="none" stroke="#5E5448" stroke-width="2">
  <path d="M110 1000 C280 930 500 930 710 1000"/>
  <path d="M104 1037 C280 968 510 968 730 1037"/>
  <path d="M120 1076 C300 1014 520 1014 690 1076"/>
</g>
"@
New-Asset -Name 'tradicao-shoemaker' -Width 1600 -Height 2000 -Code '03' -Label 'TRADICAO SAPATEIRO' -Body $traditionBody -Bg1 '#E3DACC' -Bg2 '#C9BCAA' -GrainOpacity .25

# ---------------------------------------------------------------------------
# PROCESSO
# ---------------------------------------------------------------------------
$formaBody = @"
<rect x="0" y="850" width="1200" height="350" fill="#B1A28C" opacity=".2"/>
<ellipse cx="600" cy="955" rx="360" ry="90" fill="#453D34" opacity=".16" filter="url(#soft)"/>
<g transform="translate(235 120)">
  <path d="M160 840 C120 700 130 530 200 380 C270 230 390 135 540 130 C650 126 740 184 760 280 C780 380 700 470 610 520 C500 582 470 660 420 760 C388 828 330 868 260 878 C210 884 176 872 160 840 Z" fill="#A58D6D"/>
  <path d="M212 832 C174 690 190 540 252 402 C306 282 410 192 530 187 C610 184 688 225 705 305 C724 390 652 466 575 512 C465 576 426 658 386 752 C360 812 310 843 258 850 C232 854 218 848 212 832 Z" fill="#BCA583"/>
  <path d="M255 785 C230 660 240 540 296 420 C350 304 440 240 530 235" fill="none" stroke="#F2E8DA" stroke-opacity=".35" stroke-width="16" stroke-linecap="round"/>
  <path d="M230 824 C300 790 380 790 420 840" fill="none" stroke="#6E5B43" stroke-width="3" opacity=".42"/>
  <g transform="translate(535 545)" stroke="#6E5B43" stroke-width="2" opacity=".48" fill="none">
    <circle cx="0" cy="0" r="38"/>
    <path d="M0 -38 L0 38 M-38 0 L38 0"/>
    <path d="M-38 0 L-58 0 M38 0 L58 0 M0 -38 L0 -58 M0 38 L0 58"/>
  </g>
  <path d="M122 878 L742 878" stroke="#443A2F" stroke-width="2" opacity=".3"/>
</g>
<g transform="translate(880 760)" opacity=".35" fill="none" stroke="#5A4B3A" stroke-width="3">
  <path d="M0 0 C60 -50 130 -30 160 20"/>
  <path d="M40 18 C80 -10 125 4 150 38"/>
  <circle cx="84" cy="10" r="4" fill="#5A4B3A"/>
</g>
"@
New-Asset -Name 'processo-forma' -Width 1200 -Height 1200 -Code '07' -Label 'PROCESSO FORMA' -Body $formaBody -Bg1 '#E9E2D7' -Bg2 '#D3C7B5' -GrainOpacity .24

# ---------------------------------------------------------------------------
# MEDIDAS (08-15)
# ---------------------------------------------------------------------------
function New-MeasureScene {
    param([int]$Number, [string]$Name, [string]$Label)
    $foot = @"
<path d="M190 580 C168 502 178 416 227 363 C264 322 318 319 357 350 C402 386 420 441 458 472 C510 514 586 502 636 536 C676 563 676 608 641 631 C600 658 552 641 512 625 C467 607 430 628 390 641 C330 660 258 660 210 623 C194 611 193 596 190 580 Z" fill="#8B8175"/>
<path d="M218 566 C198 496 206 430 244 385 C273 350 315 347 348 372 C384 400 402 451 436 484 C480 527 548 523 598 550 C628 568 626 596 602 609 C568 626 532 613 498 598 C456 580 422 597 384 612 C334 632 272 630 233 601 C221 592 220 579 218 566 Z" fill="#A19789" opacity=".52"/>
"@
    $body = @"
<g transform="translate(190 170)">
  <text x="0" y="130" font-family="Georgia, serif" font-size="230" fill="#4F4336" opacity=".08">0$Number</text>
  $foot
"@
    switch ($Number) {
        1 {
            $body += @"
  <g fill="none" stroke="#5D5042" stroke-width="3" opacity=".7">
    <circle cx="720" cy="270" r="100"/>
    <path d="M720 214 L720 278 L762 302"/>
    <path d="M680 214 C700 190 752 190 770 214"/>
  </g>
  <g fill="none" stroke="#8B5A2B" stroke-width="2" opacity=".65">
    <path d="M195 640 L195 722 L690 722"/>
    <path d="M195 712 L195 732 M690 712 L690 732"/>
  </g>
"@
        }
        2 {
            $body += @"
  <g fill="none" stroke="#5D5042" stroke-width="3" opacity=".55">
    <path d="M95 120 L95 730 L825 730"/>
    <path d="M95 676 C240 660 520 668 825 676"/>
    <path d="M84 610 L84 650 M106 610 L106 650"/>
  </g>
  <g transform="translate(615 200)" fill="none" stroke="#8B5A2B" stroke-width="3" opacity=".65">
    <path d="M0 0 L75 75 M75 0 L0 75"/>
  </g>
"@
        }
        3 {
            $body += @"
  <g fill="none" stroke="#8B5A2B" stroke-width="2" opacity=".7">
    <path d="M185 722 L700 722 M185 712 L185 732 M700 712 L700 732"/>
    <path d="M198 648 C340 690 530 690 670 646 M198 640 L198 658 M670 632 L670 650"/>
    <path d="M195 580 L195 700 M688 580 L688 700"/>
  </g>
  <g fill="#5D5042" font-family="Arial, sans-serif" font-size="18" letter-spacing="2" opacity=".6">
    <text x="370" y="748">COMPRIMENTO</text>
    <text x="500" y="642">LARGURA</text>
  </g>
"@
        }
        4 {
            $body += @"
  <g fill="none" stroke="#8B5A2B" stroke-width="3" opacity=".75">
    <ellipse cx="426" cy="492" rx="285" ry="128" transform="rotate(-7 426 492)"/>
    <path d="M718 573 L790 612 M786 598 L800 620 L776 625"/>
  </g>
  <g fill="none" stroke="#5D5042" stroke-width="2" opacity=".5">
    <path d="M260 330 C350 300 500 302 590 338"/>
  </g>
"@
        }
        5 {
            $body += @"
  <g fill="none" stroke="#8B5A2B" stroke-width="3" opacity=".75">
    <path d="M250 402 C330 330 540 326 622 406 C688 472 662 590 570 630"/>
    <path d="M612 398 L648 436 M626 432 L650 414"/>
  </g>
  <g fill="none" stroke="#5D5042" stroke-width="2" opacity=".45">
    <path d="M198 610 C320 672 570 668 706 602"/>
  </g>
"@
        }
        6 {
            $body += @"
  <g fill="none" stroke="#8B5A2B" stroke-width="3" opacity=".75">
    <path d="M214 580 C300 430 520 374 648 488 C718 548 710 630 646 672"/>
    <path d="M632 481 L666 500 M650 660 L676 686"/>
  </g>
  <g fill="none" stroke="#5D5042" stroke-width="2" opacity=".45">
    <path d="M190 636 C300 690 530 696 672 640"/>
  </g>
"@
        }
        7 {
            $body += @"
  <g fill="none" stroke="#5D5042" stroke-width="3" opacity=".65">
    <rect x="650" y="220" width="190" height="140" rx="18"/>
    <path d="M702 220 L702 198 L790 198 L790 220"/>
    <circle cx="745" cy="290" r="38"/>
    <path d="M820 340 L880 410 M694 210 L660 160"/>
  </g>
  <g fill="none" stroke="#8B5A2B" stroke-width="2" opacity=".65">
    <rect x="130" y="695" width="620" height="95" stroke-dasharray="10 12"/>
    <text x="310" y="752" font-family="Arial, sans-serif" font-size="17" letter-spacing="3" fill="#8B5A2B" stroke="none">4 FOTOS DE CADA PÉ</text>
  </g>
"@
        }
        8 {
            $body += @"
  <g transform="translate(30 120) scale(.78)">
    $foot
  </g>
  <g transform="translate(330 285) scale(.78)" opacity=".62">
    $foot
  </g>
  <g fill="none" stroke="#8B5A2B" stroke-width="3" opacity=".7">
    <path d="M220 790 L770 790 M220 780 L220 800 M770 780 L770 800"/>
    <path d="M495 760 L495 820"/>
  </g>
"@
        }
    }
    $body += "</g>"
    New-Asset -Name $Name -Width 1200 -Height 800 -Code ("{0:D2}" -f $Number + 7) -Label $Label -Body $body -Bg1 '#E8E1D6' -Bg2 '#D4C8B7' -GrainOpacity .2
}

New-MeasureScene -Number 1 -Name 'medidas-01' -Label 'MEDIDAS 01'
New-MeasureScene -Number 2 -Name 'medidas-02' -Label 'MEDIDAS 02'
New-MeasureScene -Number 3 -Name 'medidas-03' -Label 'MEDIDAS 03'
New-MeasureScene -Number 4 -Name 'medidas-04' -Label 'MEDIDAS 04'
New-MeasureScene -Number 5 -Name 'medidas-05' -Label 'MEDIDAS 05'
New-MeasureScene -Number 6 -Name 'medidas-06' -Label 'MEDIDAS 06'
New-MeasureScene -Number 7 -Name 'medidas-07' -Label 'MEDIDAS 07'
New-MeasureScene -Number 8 -Name 'medidas-08' -Label 'MEDIDAS 08'

# ---------------------------------------------------------------------------
# MODELOS (16-21)
# ---------------------------------------------------------------------------
$models = @(
)
foreach ($m in $models) {
    $body = @"
<ellipse cx="600" cy="1140" rx="330" ry="46" fill="#2C2721" opacity=".13" filter="url(#soft)"/>
<path d="M250 1030 C390 970 790 970 950 1030" fill="none" stroke="#6C5E4D" stroke-width="2" opacity=".22"/>
<g opacity=".18" fill="none" stroke="#5B4C3C" stroke-width="2">
  <path d="M140 260 L140 1060 M1060 260 L1060 1060"/>
  <path d="M140 260 L1060 260"/>
</g>
$(ShoeMarkup -X 100 -Y 720 -Scale 1.32 -Fill '#71695F' -Sole '#37322C' -Detail '#403A34' -Model $m.Model -Rotate -3)
<g opacity=".22" fill="#5B4C3C" font-family="Georgia, serif">
  <text x="600" y="1182" font-size="38" text-anchor="middle" letter-spacing="7">$($m.CodeName.ToUpper())</text>
  <text x="600" y="1222" font-size="15" text-anchor="middle" letter-spacing="4">DOM ARTIGIANO</text>
</g>
"@
    New-Asset -Name $m.File -Width 1200 -Height 1500 -Code $m.Code -Label $m.Label -Body $body -Bg1 $m.Bg1 -Bg2 $m.Bg2 -GrainOpacity .22
}

# ---------------------------------------------------------------------------
# EXOTICOS (25-32)
# ---------------------------------------------------------------------------
# Todos os couros exóticos usam fotografias em assets/img; não há placeholders.

# ---------------------------------------------------------------------------
# PERSONALIZACOES (33-40)
# ---------------------------------------------------------------------------
# Acabamento liso e Tressê e o solado de couro usam fotografias em assets/img; solado EVA e bridão seguem como placeholders.

$soladoEvaBody = @"
<g transform="translate(80 280) rotate(-8 430 350)">
  <path d="M50 380 C180 220 680 190 860 300 C940 349 940 510 850 560 C650 670 220 650 80 550 C10 498 10 430 50 380 Z" fill="#DDD8CE"/>
  <path d="M85 400 C210 270 650 246 810 334 C870 368 870 486 802 522 C620 610 260 596 120 518 C65 486 58 438 85 400 Z" fill="#F4F4F2"/>
  <path d="M105 435 C240 322 630 300 785 368" fill="none" stroke="#BCB6AA" stroke-width="4" opacity=".55"/>
  <path d="M96 492 C240 570 610 584 790 500" fill="none" stroke="#B5AEA2" stroke-width="4" opacity=".55"/>
  <g fill="none" stroke="#C4BEB3" stroke-width="2" opacity=".6">
    <path d="M155 440 C310 352 640 350 830 428"/>
    <path d="M150 510 C320 602 650 608 832 500"/>
    <path d="M180 370 C350 290 620 288 775 354"/>
  </g>
</g>
"@
New-Asset -Name 'solado-eva' -Width 1000 -Height 1250 -Code '36' -Label 'SOLADO EVA' -Body $soladoEvaBody -Bg1 '#EAE4DA' -Bg2 '#D6CBBE' -GrainOpacity .18

$bridaoConfig = @(
    @{File='bridao-sem'; Code='37'; Label='BRIDAO SEM'; Type='none'},
    @{File='bridao-couro'; Code='38'; Label='BRIDAO COURO'; Type='couro'},
    @{File='bridao-minimalista'; Code='39'; Label='BRIDAO MINIMALISTA'; Type='minimalista'},
    @{File='bridao-horsebit'; Code='40'; Label='BRIDAO HORSEBIT'; Type='horsebit'},
    @{File='bridao-tassel'; Code='41'; Label='BRIDAO TASSEL'; Type='tassel'}
)
foreach ($b in $bridaoConfig) {
    $body = @"
<rect x="0" y="0" width="1000" height="1250" fill="none"/>
<g opacity=".18" fill="none" stroke="#5B4C3C" stroke-width="2">
  <path d="M210 120 L210 1130 M790 120 L790 1130"/>
  <path d="M210 120 L790 120"/>
</g>
$(TopShoeMarkup -X 80 -Y -220 -Scale .84 -Fill '#736B61' -Detail '#3F3933' -Bridao $b.Type -Rotate 0)
<g fill="none" stroke="#8B5A2B" stroke-width="2" opacity=".38">
  <circle cx="500" cy="650" r="270"/>
</g>
"@
    New-Asset -Name $b.File -Width 1000 -Height 1250 -Code $b.Code -Label $b.Label -Body $body -Bg1 '#E8E1D6' -Bg2 '#D3C7B6' -GrainOpacity .2
}

# ---------------------------------------------------------------------------
# SHOWROOM (42-53)
# ---------------------------------------------------------------------------
$showroom = @(
    @{File='showroom-01'; Code='42'; Label='SHOWROOM 01'; W=1200; H=1500; Ratio='4x5'; Model='loafer'; ShoeFill='#777066'; Scheme='portraitA'},
    @{File='showroom-02'; Code='43'; Label='SHOWROOM 02'; W=1200; H=1200; Ratio='1x1'; Model='derby'; ShoeFill='#665F57'; Scheme='squareA'},
    @{File='showroom-03'; Code='44'; Label='SHOWROOM 03'; W=1500; H=1000; Ratio='3x2'; Model='oxford'; ShoeFill='#7A7165'; Scheme='wideA'},
    @{File='showroom-04'; Code='45'; Label='SHOWROOM 04'; W=1200; H=1500; Ratio='4x5'; Model='monkstrap'; ShoeFill='#696158'; Scheme='portraitB'},
    @{File='showroom-05'; Code='46'; Label='SHOWROOM 05'; W=1200; H=1200; Ratio='1x1'; Model='chelsea'; ShoeFill='#766D62'; Scheme='squareB'},
    @{File='showroom-06'; Code='47'; Label='SHOWROOM 06'; W=1500; H=1000; Ratio='3x2'; Model='wholecut'; ShoeFill='#5F5851'; Scheme='wideB'},
    @{File='showroom-07'; Code='48'; Label='SHOWROOM 07'; W=1200; H=1500; Ratio='4x5'; Model='loafer'; ShoeFill='#81776B'; Scheme='portraitC'},
    @{File='showroom-08'; Code='49'; Label='SHOWROOM 08'; W=1200; H=1200; Ratio='1x1'; Model='derby'; ShoeFill='#6E665D'; Scheme='squareC'},
    @{File='showroom-09'; Code='50'; Label='SHOWROOM 09'; W=1500; H=1000; Ratio='3x2'; Model='oxford'; ShoeFill='#736B61'; Scheme='wideC'},
    @{File='showroom-10'; Code='51'; Label='SHOWROOM 10'; W=1200; H=1500; Ratio='4x5'; Model='monkstrap'; ShoeFill='#7A7166'; Scheme='portraitD'},
    @{File='showroom-11'; Code='52'; Label='SHOWROOM 11'; W=1200; H=1200; Ratio='1x1'; Model='chelsea'; ShoeFill='#655E56'; Scheme='squareD'},
    @{File='showroom-12'; Code='53'; Label='SHOWROOM 12'; W=1500; H=1000; Ratio='3x2'; Model='wholecut'; ShoeFill='#6B635A'; Scheme='wideD'}
)
foreach ($s in $showroom) {
    $xScale = 1
    $yScale = 1
    switch ($s.Scheme) {
        'portraitA' {
            $body = @"
<ellipse cx="600" cy="1120" rx="360" ry="46" fill="#221E1A" opacity=".13" filter="url(#soft)"/>
<rect x="100" y="900" width="1000" height="220" fill="#B9AA94" opacity=".22"/>
$(ShoeMarkup -X 70 -Y 680 -Scale 1.35 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate -6)
<g opacity=".18" fill="none" stroke="#5B4D3E" stroke-width="2">
  <circle cx="940" cy="300" r="126"/><circle cx="940" cy="300" r="74"/>
  <path d="M940 174 L940 426 M814 300 L1066 300"/>
</g>
"@
        }
        'squareA' {
            $body = @"
<ellipse cx="620" cy="920" rx="350" ry="42" fill="#221E1A" opacity=".14" filter="url(#soft)"/>
<path d="M0 790 C250 740 500 760 730 730 C930 704 1060 710 1200 680 L1200 900 L0 900 Z" fill="#B4A58F" opacity=".26"/>
$(ShoeMarkup -X 80 -Y 530 -Scale 1.25 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate -2)
<g opacity=".2" fill="none" stroke="#5B4D3E" stroke-width="2">
  <rect x="870" y="170" width="220" height="150"/>
  <path d="M870 170 L1090 320 M1090 170 L870 320"/>
</g>
"@
        }
        'wideA' {
            $body = @"
<ellipse cx="760" cy="760" rx="390" ry="44" fill="#221E1A" opacity=".14" filter="url(#soft)"/>
<rect x="0" y="680" width="1500" height="190" fill="#B6A791" opacity=".22"/>
$(ShoeMarkup -X 190 -Y 440 -Scale 1.32 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate -3)
<g opacity=".17" fill="none" stroke="#5B4D3E" stroke-width="2">
  <path d="M80 140 L80 560 M80 140 L430 140"/>
  <path d="M1200 160 C1290 230 1310 340 1250 430"/>
</g>
"@
        }
        'portraitB' {
            $body = @"
<ellipse cx="590" cy="1120" rx="360" ry="48" fill="#221E1A" opacity=".14" filter="url(#soft)"/>
<path d="M0 870 C250 810 470 830 670 800 C880 768 1040 776 1200 740 L1200 1000 L0 1000 Z" fill="#B3A48E" opacity=".25"/>
$(ShoeMarkup -X 70 -Y 700 -Scale 1.32 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate 4)
<g opacity=".18" fill="none" stroke="#5B4D3E" stroke-width="2">
  <circle cx="250" cy="280" r="100"/><circle cx="250" cy="280" r="58"/>
</g>
"@
        }
        'squareB' {
            $body = @"
<ellipse cx="620" cy="920" rx="350" ry="46" fill="#221E1A" opacity=".14" filter="url(#soft)"/>
<rect x="0" y="780" width="1200" height="180" fill="#B6A791" opacity=".22"/>
$(ShoeMarkup -X 80 -Y 545 -Scale 1.24 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate -4)
<g opacity=".18" fill="none" stroke="#5B4D3E" stroke-width="2">
  <path d="M110 190 C230 120 380 140 500 210"/>
  <path d="M860 200 C970 160 1060 180 1120 250"/>
</g>
"@
        }
        'wideB' {
            $body = @"
<ellipse cx="760" cy="765" rx="410" ry="48" fill="#221E1A" opacity=".13" filter="url(#soft)"/>
<rect x="0" y="690" width="1500" height="200" fill="#B3A48E" opacity=".2"/>
$(ShoeMarkup -X 145 -Y 445 -Scale 1.4 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate 2)
<g opacity=".18" fill="none" stroke="#5B4D3E" stroke-width="2">
  <path d="M90 170 L410 170 M250 170 L250 520"/>
  <circle cx="1230" cy="240" r="100"/>
</g>
"@
        }
        'portraitC' {
            $body = @"
<ellipse cx="600" cy="1125" rx="355" ry="44" fill="#221E1A" opacity=".13" filter="url(#soft)"/>
<path d="M0 910 C260 870 470 890 680 850 C890 810 1050 820 1200 790 L1200 1020 L0 1020 Z" fill="#B6A791" opacity=".24"/>
$(ShoeMarkup -X 95 -Y 720 -Scale 1.28 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate -8)
<g opacity=".17" fill="none" stroke="#5B4D3E" stroke-width="2">
  <path d="M820 180 C930 230 970 330 940 450"/>
  <path d="M890 180 C1000 230 1040 330 1010 450"/>
</g>
"@
        }
        'squareC' {
            $body = @"
<ellipse cx="610" cy="925" rx="360" ry="46" fill="#221E1A" opacity=".13" filter="url(#soft)"/>
<rect x="0" y="790" width="1200" height="170" fill="#B6A791" opacity=".22"/>
$(ShoeMarkup -X 60 -Y 555 -Scale 1.28 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate 3)
<g opacity=".18" fill="none" stroke="#5B4D3E" stroke-width="2">
  <circle cx="890" cy="280" r="110"/><circle cx="890" cy="280" r="64"/>
  <path d="M160 220 L350 220 M160 220 L160 410"/>
</g>
"@
        }
        'wideC' {
            $body = @"
<ellipse cx="770" cy="768" rx="410" ry="46" fill="#221E1A" opacity=".14" filter="url(#soft)"/>
<rect x="0" y="700" width="1500" height="200" fill="#B6A791" opacity=".21"/>
$(ShoeMarkup -X 180 -Y 445 -Scale 1.36 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate -2)
<g opacity=".17" fill="none" stroke="#5B4D3E" stroke-width="2">
  <path d="M110 160 L440 160 M110 160 L110 540"/>
  <path d="M1260 180 C1340 240 1360 330 1310 430"/>
</g>
"@
        }
        'portraitD' {
            $body = @"
<ellipse cx="600" cy="1120" rx="360" ry="46" fill="#221E1A" opacity=".13" filter="url(#soft)"/>
<path d="M0 900 C260 850 470 870 680 830 C880 794 1050 804 1200 770 L1200 1010 L0 1010 Z" fill="#B3A48E" opacity=".24"/>
$(ShoeMarkup -X 120 -Y 710 -Scale 1.28 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate 5)
<g opacity=".18" fill="none" stroke="#5B4D3E" stroke-width="2">
  <circle cx="280" cy="270" r="95"/><path d="M185 270 L375 270 M280 175 L280 365"/>
</g>
"@
        }
        'squareD' {
            $body = @"
<ellipse cx="600" cy="930" rx="355" ry="45" fill="#221E1A" opacity=".14" filter="url(#soft)"/>
<rect x="0" y="790" width="1200" height="180" fill="#B3A48E" opacity=".22"/>
$(ShoeMarkup -X 85 -Y 560 -Scale 1.25 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate -3)
<g opacity=".17" fill="none" stroke="#5B4D3E" stroke-width="2">
  <path d="M150 150 L430 150 M150 150 L150 430"/>
  <path d="M850 170 C990 210 1040 310 1010 430"/>
</g>
"@
        }
        'wideD' {
            $body = @"
<ellipse cx="760" cy="765" rx="410" ry="45" fill="#221E1A" opacity=".13" filter="url(#soft)"/>
<rect x="0" y="685" width="1500" height="210" fill="#B6A791" opacity=".2"/>
$(ShoeMarkup -X 170 -Y 445 -Scale 1.36 -Fill $s.ShoeFill -Sole '#35302B' -Detail '#3B3530' -Model $s.Model -Rotate 0)
<g opacity=".18" fill="none" stroke="#5B4D3E" stroke-width="2">
  <rect x="1060" y="150" width="250" height="170"/>
  <path d="M1060 150 L1310 320 M1310 150 L1060 320"/>
</g>
"@
        }
    }
    New-Asset -Name $s.File -Width $s.W -Height $s.H -Code $s.Code -Label $s.Label -Body $body -Bg1 '#E7E0D5' -Bg2 '#D1C5B3' -GrainOpacity .22
}

Write-Output "Generated $script:assetCount placeholder assets in $outDir"

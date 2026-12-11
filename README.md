# DOM ARTIGIANO — site institucional

Site de uma página para a DOM ARTIGIANO, sapataria artesanal sob medida.
HTML, CSS e JavaScript puros, sem dependências de build. Basta abrir
`index.html` no navegador.

## Estrutura

```
index.html                     página completa (10 seções + rodapé)
styles.css                     sistema visual, layout e responsividade
script.js                      interações e animações
assets/favicon.svg             ícone do site
assets/img/                    30 placeholders em SVG + fotografias de Tradição, Materiais, Couros, Exóticos, Detalhes e Categorias
tools/generate-placeholders.ps1  gerador das imagens provisórias
robots.txt                     diretivas para mecanismos de busca
```

## Seções

| Seção | Conteúdo |
| --- | --- |
| `#inicio` | Hero em tela cheia, lema e chamada para o processo |
| `#tradicao` | História do ateliê, imagem + texto |
| `#materiais` | Palmilha, forro e sola, com atributos |
| `#processo` | Cinco escolhas + modal de medidas em oito passos |
| `#modelos` | Carrossel arrastável com seis categorias |
| `#couros` | Abas Nobuck, Floater e Cromo Alemão, com amostras de cor |
| `#exoticos` | Oito couros exóticos em grade escura |
| `#detalhes` | Acabamento, solado e bridão |
| `#showroom` | Galeria em mosaico com lightbox |
| `#contato` | Canais de atendimento e acesso ao guia de medidas |

## Imagens

Cada imagem traz um atributo `data-layer` com o código de camada usado no
briefing (por exemplo, `IMG 01 - hero-desktop`). Os arquivos atuais são
placeholders neutros em tons de cinza. Tradição, Materiais, os três couros
(Nobuck, Floater e Cromo Alemão), os oito exóticos, os acabamentos Baby Cow Liso
e Tressê e todas as categorias (Loafer, Derby, Oxford, Wholecut, Monk Strap e
Bota Chelsea) já usam fotografias definitivas (`tradicao-shoemaker.jpg`,
`material-palmilha.jpg`, `material-forro.jpg`, `material-sola.jpg`,
`modelo-loafer.jpg`, `modelo-derby.jpg`, `modelo-oxford.jpg`,
`modelo-wholecut.jpg`, `modelo-monkstrap.jpg`, `modelo-chelsea.jpg`,
`couro-nobuck-base.jpg`, `couro-floater-base.jpg`, `couro-cromo-base.jpg`,
`exotico-tubarao.jpg`, `exotico-crocodilo.jpg`, `exotico-pirarucu.jpg`,
`exotico-lagarto.jpg`, `exotico-canguru.jpg`, `exotico-raia.jpg`,
`exotico-avestruz.jpg`, `exotico-python.jpg`, `acabamento-liso.jpg` e
`acabamento-trancado.jpg`). Para
as demais, substitua por fotografias otimizadas em WebP mantendo os mesmos nomes
de arquivo ou atualize os caminhos em `index.html`; os `alt` descritivos já
estão preenchidos.

- Materiais: `material-palmilha.jpg`, `material-forro.jpg` e `material-sola.jpg`
  são as fotografias da palmilha, do forro em baby cow e da sola alemã

- Hero: fundo branco tipográfico; `hero-desktop.svg` e `hero-mobile.svg` ficam
  disponíveis para uso futuro
- Categorias: `modelo-loafer.jpg`, `modelo-derby.jpg`, `modelo-oxford.jpg`,
  `modelo-wholecut.jpg`, `modelo-monkstrap.jpg` e `modelo-chelsea.jpg` são as
  fotografias de todas as categorias
- Couros: `couro-nobuck-base.jpg`, `couro-floater-base.jpg` e
  `couro-cromo-base.jpg` são as fotografias de Nobuck, Floater e Cromo Alemão,
  convertidas em base neutra para serem tingidas por CSS
- Exóticos: `exotico-tubarao.jpg`, `exotico-crocodilo.jpg`, `exotico-pirarucu.jpg`,
  `exotico-lagarto.jpg`, `exotico-canguru.jpg`, `exotico-raia.jpg`,
  `exotico-avestruz.jpg` e `exotico-python.jpg` são as fotografias de tubarão,
  crocodilo, pirarucu, lagarto, canguru, raia, avestruz e Python
- Detalhes: `acabamento-liso.jpg` e `acabamento-trancado.jpg` são as fotografias
  dos acabamentos Baby Cow Liso e Tressê; `solado-*.svg` e `bridao-*.svg` seguem
  como placeholders
- Showroom: `showroom-01.svg` … `showroom-12.svg`
- Medidas: `medida-01.svg` … `medida-08.svg`

## Comportamento

- Cabeçalho fixo que muda de transparente para branco com desfoque ao rolar.
- Menu mobile em tela cheia, fecha com `Esc`, link ou botão.
- Animações de entrada com IntersectionObserver e `prefers-reduced-motion`
  respeitado (revelações desativadas).
- Modal de medidas controlável por teclado, com barra de progresso.
- Carrossel com arraste, setas e limites.
- Abas de couro com navegação por setas, amostras e lente de zoom (desktop).
- Lightboxes de exóticos e showroom com setas do teclado.
- Contato por e-mail e acesso ao guia de medidas, sem formulário.

## Desenvolvimento

Não há etapa de build. Para regenerar os placeholders:

```powershell
powershell -ExecutionPolicy Bypass -File tools/generate-placeholders.ps1
```

O script regenera todos os placeholders em tons de cinza.

As fontes Cormorant Garamond e Inter são carregadas do Google Fonts, com
alternativas locais (Times New Roman/Georgia e Helvetica/Arial) caso a rede
não esteja disponível.

# Reverter para o logo e o favicon v1

Cópia byte a byte dos arquivos da v1 (moeda `#360511`, anel e emblema em carmesim `#ff5e6f`), feita antes do logo v2 do design system v2 (DSV-15).

| Arquivo | Uso |
| ------- | --- |
| `icon.svg` | favicon SVG e marca da navegação |
| `icon.png` | favicon PNG e ícone 512 do manifest |
| `icon-maskable.png` | ícone maskable 512 do manifest |
| `apple-touch-icon.png` | ícone 180 do iOS |

## Comandos (na raiz do repositório)

```bash
cp -p public/branding/v1/icon.svg public/branding/v1/icon.png public/branding/v1/icon-maskable.png public/branding/v1/apple-touch-icon.png public/
for f in icon.svg icon.png icon-maskable.png apple-touch-icon.png; do cmp "public/$f" "public/branding/v1/$f"; done
sed -i 's|<meta name="theme-color" content="#150a0d">|<meta name="theme-color" content="#360511">|' app/views/layouts/application.html.erb
sed -i 's|"theme_color": "#150a0d"|"theme_color": "#360511"|; s|"background_color": "#0a0708"|"background_color": "#360511"|' app/views/pwa/manifest.json.erb
```

Os fontes do logo v2 (`public/branding/logo.svg` e `public/branding/logo-maskable.svg`) podem ficar: nada os referencia além dos PNG gerados a partir deles.

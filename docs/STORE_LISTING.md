# Store listing

Everything for **Grow > Store presence** in the Play Console. The texts are
files, one per field, so that they can be copied without formatting:

```
store/listing/<language>/title.txt     at most 30 characters
store/listing/<language>/short.txt     at most 80 characters
store/listing/<language>/full.txt      at most 4,000 characters
store/listing/<language>/captions.txt  text on the seven screenshots
store/feature_graphic.png              1024x500, from tool/feature_graphic.sh
```

`tool/store_assets.sh` draws the screenshots from the real game in every
language and packs all of it into `build/gluggle-store-assets.zip`. The same
file is attached to the latest GitHub release.

## Titles and short descriptions

| Play language | Title | Short description |
|---|---|---|
| `en-US` | Gluggle: Water Sort Puzzle | Pour, match and relax. A color sort puzzle with endless levels, even offline. |
| `de-DE` | Gluggle: Farben sortieren | Gießen, sortieren, entspannen. Farbrätsel mit endlosen Leveln, auch offline. |
| `es-ES` | Gluggle: Ordena los colores | Vierte, ordena y relájate. Puzle de colores con niveles infinitos, sin conexión. |
| `fr-FR` | Gluggle : tri de couleurs | Verse, trie, détends-toi. Puzzle de couleurs aux niveaux infinis, hors ligne. |
| `id` | Gluggle: Puzzle Sortir Air | Tuang, cocokkan, santai. Puzzle sortir warna dengan level tanpa akhir, offline. |
| `it-IT` | Gluggle: ordina i colori | Versa, ordina e rilassati. Puzzle di colori con livelli infiniti, anche offline. |
| `pt-BR` | Gluggle: Ordenar Cores | Despeje, ordene e relaxe. Quebra-cabeça de cores com níveis infinitos, offline. |
| `sr` | Gluggle: sortiranje boja | Sipaj, složi, opusti se. Slagalica sa bojama i bezbroj nivoa, i bez interneta. |
| `tr-TR` | Gluggle: Su Sıralama Bulmacası | Dök, eşleştir, rahatla. Sonsuz seviyeli renk sıralama bulmacası, çevrimdışı da. |

Google Play has one Serbian entry (`sr`), and ours is in Latin script.

## Screenshots

Seven phone screenshots per language, 1080x1920. Google asks games for at least
three of this size to be recommended in the store.

| # | Shows | English caption |
|---|---|---|
| 1 | A pour in a level | Pour. Match. Relax. |
| 2 | The win screen | Every win feels good |
| 3 | A hard level with 16 tubes | Endless levels |
| 4 | The Daily Challenge | A new puzzle every day |
| 5 | Neon tubes on the night background | Pick your own look |
| 6 | Color symbols | Symbols for every color |
| 7 | A hint | Stuck? Take a hint |

Still open: a short gameplay video. Google Play shows games with a video in
more places.

## Rules we follow

- No "free", "best", "#1", emoji or all capitals in the title.
- Nothing in the texts that the game does not do. Check them when a feature
  changes.
- Keywords appear in normal sentences: water sort, color sort, liquid sort,
  puzzle, relaxing, offline, brain.

## Ideas to test after launch

Use **Store listing experiments** with one change at a time, in this order:

1. Icon: the pouring tube against a close-up of one full tube.
2. First screenshot: level 38 against the win screen.
3. Short description: "relax" against "train your brain".

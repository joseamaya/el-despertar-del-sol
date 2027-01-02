# 0032 · Los aliados del ayllu pueden matar

**Fecha:** 2026-12-29 · **Estado:** aceptada (la pidió el desarrollador); valores propuestos por el agente, pendientes
de que los juegue

## Contexto
- **Hasta ahora solo distraían, y era a propósito.** `0012` (punto 2) decidió que los comuneros atrajeran cada uno a
  un chanca «sin dar golpes decisivos», y el cierre de F4 lo repite: «distraen a chancas y no matan». Por eso su golpe,
  `comunero_golpe.tres`, tenía 0 de daño y solo gastaba postura.
- El desarrollador pidió que los del ayllu que pelean junto a Cusi puedan matar.

## Decisión
1. **Los golpes de los aliados quitan vida y pueden matar.** Reemplaza el «sin dar golpes decisivos» de `0012`; el
   resto de `0012` sigue igual. Vale para todos los que vienen por el Apoyo: los comuneros del paso de Carmenca y los
   hombres de los curacas.
2. **Una muerte es una muerte, la cause quien la cause:** la misma animación, el mismo conteo en el objetivo, los
   mismos refuerzos y el mismo avance de la misión.
3. **Cusi sigue siendo el protagonista.** No cambia el reparto: el chanca más cercano siempre es suyo, y cuando no le
   queda ninguno libre vuelve el más cercano de los que estaban entretenidos.

| Valor | Archivo | Antes | Ahora |
| --- | --- | --- | --- |
| Daño por golpe | `resources/combat/attacks/enemy/comunero_golpe.tres`, `damage` | 0 | 20 |
| Pausa entre golpes | `resources/enemies/comunero.tres`, `attack_cooldown_min` y `_max` | 2,5–4,0 s | 2,0–3,0 s |

Un chanca tiene 100 de vida: son 5 golpes acertados. Los de Cusi quitan de 18 a 22 los ligeros y 32 el pesado.

**Medido** en el paso de Carmenca, con Cusi sin atacar y los dos comuneros peleando solos (tres semillas, seis muertes):
un comunero tarda entre 28 y 112 s en matar a su chanca, 66 s de media. Con 10 de daño y la pausa de antes tardaba más
de 110 s: en una pelea normal no habría matado nunca.

## Consecuencias
- **El Apoyo pesa más:** aunque el aliado no llegue a matar, el chanca que vuelve hacia Cusi llega herido.
- **El último chanca suele ser de Cusi,** porque el reparto se lo devuelve. Si un golpe del aliado ya iba en camino y lo
  mata, el encuentro termina igual.
- **Sin cambiar:** un aliado que acaba con su chanca, o al que se lo quitan, se retira y no ayuda a Cusi con el suyo.
  Un jugador de la F5 lo pidió (`docs/fases/F5-resultados.md`, O1); es otra decisión.
  **Cambiado por `0034`** (2027-01-02): ahora sí ayuda.

## Cuándo revisarla
- Al jugarla: si los aliados matan demasiado, se baja `damage`; si no se nota, se sube o se acorta la pausa.

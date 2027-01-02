# 0033 · Cusi no va solo: la escolta

**Fecha:** 2027-01-02 · **Estado:** aceptada (la pidió el desarrollador y aprobó el plan); valores propuestos por el
agente, pendientes de que los juegue

## Contexto
- El desarrollador lo vio al jugar: los hombres que Cusi gana en Carmenca desaparecen, y un príncipe inca no anda solo.
- En F10 se quitaron los comuneros de las misiones A–C porque aparecían por error en su tercer combate.

![La escolta, corriendo y en descanso](../img/f15/escolta.jpg)

## Decisión
1. **Dos hombres de Carmenca van con Cusi** en «Lo que se llevaron», «Los presos de Conchacalla», «Irse o quedarse» y
   «Ante los curacas», si recuperó las llamas. Están con él desde el inicio del nivel.
2. **Si no las recuperó, va un guerrero leal** de los de Vicaquirao. Nunca va solo, y ayudar sigue valiendo más.
3. **Caminan a sus lados,** no detrás, para no tapar la cámara. Cusi los atraviesa: no le cierran el paso.
4. **Pelean con las reglas de `0032`:** cada uno se lleva a un chanca, y el más cercano es siempre de Cusi.
5. **Quien cae vuelve** en el siguiente punto de control o combate. Nadie muere para siempre.
6. **Los que llegan a mitad de nivel también se quedan:** los del paso de Carmenca suben con él a la cumbre, y los
   hombres de los curacas lo siguen entre los dos combates.
7. **Sigue solo** en el prólogo, hasta encontrar a Vicaquirao, y en Susurpuquio, como cuenta Betanzos (cap. VII). En el
   centro, los de Carmenca están en la plaza.
8. **Uno de ellos lo dice en el centro,** la primera vez que Cusi llega (textos aprobados por el desarrollador el
   2027-01-02). Habla el que irá con él en las misiones:
   - Comunero: «Nos devolviste las llamas, señor. Donde vayas, iremos contigo.»
   - Guerrero leal: «Vicaquirao me manda contigo, señor. No andarás solo.»

![Las dos frases](../img/f15/escolta-frases.jpg)

Valores en `resources/tuning/ally_follow.tres`; quién va, en `resources/tuning/support_allies_escolta.tres`.

## Consecuencias
- «Ante los curacas» pasa de 5 aliados como máximo a 6.
- **Contra un solo chanca** ayudan a Cusi (`0034`). Pasa en un combate de Provisiones y en otro de los presos.
- **La dificultad no se ha juzgado:** las misiones se equilibraron para Cusi solo. El bot, que no puede morir, tarda
  casi lo mismo en los combates de Provisiones: 76 s con escolta y 80 s sin ella (una partida de cada una), medido antes de `0034`.
- **Coste medido:** unas 8 llamadas de dibujo y 0,01 M de primitivas más por combate. Los FPS quedan **sin medir**: había
  otro proyecto usando la GPU y las pasadas, con y sin escolta, no se podían comparar.

## Cuándo revisarla
- Al jugarla: si sobran aliados, se baja `count`; si estorban, se ajusta `aside` o `behind`.

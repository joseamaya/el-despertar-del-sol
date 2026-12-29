# F15 · La visión de Susurpuquio, rehecha

**Fecha:** 2026-12-29 · **Pedido:** «mejora la imagen en Susurpuquio, es solo un esqueleto;
tiene que ser realista e impactante».

![Antes y ahora](../img/f15/vision-antes-ahora.jpg)

## Qué fallaba

- La figura era el maniquí de pruebas, desnudo y de un blanco plano.
- La cámara del jugador la miraba de lejos y Cusi la tapaba.
- El agua era un disco blanco quemado, y el cristal, una caja.
- Cusi rezaba de pie, con la maza y el escudo en las manos.

## Qué hay ahora

![La secuencia](../img/f15/vision-secuencia.jpg)

| Parte | Cómo |
| --- | --- |
| La figura | Una persona de luz: rostro, manos abiertas, pelo con raya al medio, túnica hasta los pies y manto. Sale del mismo proceso que los demás personajes (`people.py`, `figura`) y mide un tercio más que un hombre |
| Su luz | `vision_figure.gdshader`: pliegues con sombra azul y borde claro. Se forma del agua hacia arriba, el ruedo se deshilacha y la tela flota |
| El agua | Luz desde el fondo con dibujo de ondas, y anillos donde cae el cristal |
| El aire | Niebla baja, gotas que suben y un resplandor detrás, sin rayos ni aureola |
| El cristal | Una placa tosca de bordes trabajados que gira al caer y salpica |
| La fuente | Dos hiladas de canto rodado en vez de piedras con facetas |
| Cusi | Deja las armas en el suelo, se arrodilla y levanta el rostro hacia la figura |
| La cámara | Seis planos propios (`VisionShot`): el cristal, la figura, uno por frase y la despedida. En la segunda frase se ven al fondo los fuegos chancas |

Al terminar vuelven la cámara, las armas, la luna y la luz del cielo. Los valores están en
`resources/levels/susurpuquio_vision.tres` y `scripts/world/vision_tuning.gd`.

## Canon: por confirmar

- **Las tres frases no cambian**, y el juego sigue sin decir quién habla.
- **La figura ya no es una silueta sin rasgos**, que era la opción A aprobada en F11. Ahora
  tiene rostro y ropa. No lleva tocado, orejeras, rayos, culebras, pumas ni bastón: una prueba
  comprueba que solo viste túnica y manto.
- La fila del registro («figura de luz con forma humana») sigue siendo cierta y no la he tocado.
- **La ropa es licencia:** ningún cronista leído la describe así. Si la apruebas, propongo añadir
  a esa fila: «La túnica larga, el manto y el pelo suelto de la figura son licencia del juego».

## Rendimiento

1080p, 3D a 0,833, equipo de referencia, en el plano más abierto:

| | Mediana | p95 |
| --- | --- | --- |
| Con la figura | 11,6 ms | 12,4 ms |
| Sin la figura ni su luz | 8,6 ms | 9,8 ms |

El límite es 16,7 ms. La primera versión, con dos luces, costaba bastante más: ahora la luz de
la fuente crece hasta ser la de la figura. Son las cifras de los tramos en que el equipo estuvo
libre; otro programa lo ocupó durante parte de la medición.

## No verificado

- El ritmo jugándolo con mando o teclado, y en Windows.
- La escena no tiene sonido nuevo.
- La medición no cubre todos los planos con el equipo libre.

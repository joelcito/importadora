# language: es
Característica: Ventas y existencias

  @HU-11 @RF-13 @RF-14 @RF-16 @RNF-04 @RNF-05
  Escenario: Registrar una venta de dos productos
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Y el producto "DISCO-SSD" con precio 10000, mínimo 2 y stock 8
    Cuando vendo un concentrador y dos discos
    Entonces la venta guarda las dos líneas y suma 300 bolivianos
    Y el producto "HUB-USB" conserva un stock de 1
    Y el producto "DISCO-SSD" conserva un stock de 6

  @HU-11 @RF-13 @RF-14 @RF-16 @RNF-04 @RNF-05
  Escenario: Rechazar productos repetidos en una venta
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando vendo el concentrador en dos líneas de la misma venta
    Entonces se informa que la primera línea repite un producto
    Y el producto "HUB-USB" conserva un stock de 2

  @HU-12 @RF-13 @RF-16 @RNF-04 @RNF-05
  Escenario: Vender exactamente las existencias disponibles
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando vendo los dos concentradores disponibles
    Entonces se registra la venta por 200 bolivianos
    Y el producto "HUB-USB" conserva un stock de 0

  @HU-12 @RF-13 @RF-16 @RNF-04 @RNF-05
  Escenario: Rechazar la venta completa si una línea supera el stock
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Y el producto "DISCO-SSD" con precio 10000, mínimo 2 y stock 8
    Cuando vendo dos discos y tres concentradores
    Entonces se informa que faltan concentradores
    Y el producto "HUB-USB" conserva un stock de 2
    Y el producto "DISCO-SSD" conserva un stock de 8
    Cuando consulto el historial de ventas
    Entonces no aparece ninguna venta parcial

  @HU-13 @RF-14 @RF-19 @RF-20
  Escenario: Consultar el precio histórico de una venta
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Y que se registró una venta del concentrador
    Cuando consulto el historial de ventas
    Entonces el historial contiene una venta
    Cuando actualizo el nombre y el precio del concentrador
    Entonces se guardan el nombre y el precio y permanece una unidad
    Cuando consulto el detalle de la venta registrada
    Entonces el detalle conserva el precio original de 100 bolivianos

  @HU-13 @RF-14 @RF-19 @RF-20
  Escenario: Consultar el detalle de una venta inexistente
    Dado que soy administrador autenticado
    Cuando consulto el detalle de una venta inexistente
    Entonces el sistema informa que la venta no existe

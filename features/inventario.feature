# language: es
Característica: Entradas e inventario

  @HU-09 @RF-11 @RNF-07
  Escenario: Registrar una reposición con nota
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando recibo seis concentradores con la nota Reposición de vitrina
    Entonces se registran seis unidades con la nota, fecha y responsable
    Y el producto "HUB-USB" conserva un stock de 8

  @HU-09 @RF-11 @RNF-07
  Escenario: Proteger el saldo de una entrada vacía
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando recibo 0 unidades del concentrador
    Entonces se rechaza la cantidad de entrada
    Y el producto "HUB-USB" conserva un stock de 2

  @HU-10 @RF-11 @RNF-07
  Escenario: Aceptar una entrada de una sola unidad
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando recibo 1 unidades del concentrador
    Entonces la entrada queda registrada con responsable y fecha
    Y el producto "HUB-USB" conserva un stock de 3

  @HU-10 @RF-11 @RNF-07
  Esquema del escenario: Rechazar cantidades de entrada fuera de rango
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando recibo <cantidad> unidades del concentrador
    Entonces se rechaza la cantidad de entrada
    Y el producto "HUB-USB" conserva un stock de 2

    Ejemplos:
      | cantidad |
      | 0 |
      | -3 |
      | 1.5 |
      | 100001 |

  @HU-14 @RF-10
  Escenario: Incluir el saldo igual al mínimo
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Y el producto "UPS-650" con precio 10000, mínimo 2 y stock 0
    Y el producto "DISCO-SSD" con precio 10000, mínimo 2 y stock 4
    Cuando filtro productos con nivel bajo
    Entonces solo aparecen los productos con saldo bajo o agotado
    Cuando filtro productos agotados
    Entonces solo aparece el UPS agotado

  @HU-14 @RF-10
  Escenario: Buscar niveles bajos cuando el saldo supera el mínimo
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 3
    Cuando filtro productos con nivel bajo
    Entonces el filtro no devuelve productos

  @HU-15 @RF-12
  Escenario: Consultar entradas y salidas del concentrador
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Y que se registró una venta del concentrador
    Cuando consulto los movimientos del concentrador
    Entonces constan dos unidades recibidas, una vendida y una disponible

  @HU-15 @RF-12
  Escenario: Consultar movimientos de un producto inexistente
    Dado que soy administrador autenticado
    Cuando consulto los movimientos de un producto inexistente
    Entonces el sistema informa que el producto no existe

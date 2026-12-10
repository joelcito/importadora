# language: es
Característica: Sucursales, series y documentos comerciales

  @HU-17 @RF-04
  Escenario: Dar de alta una sucursal
    Dado que soy administrador autenticado
    Cuando registro la sucursal Sur
    Entonces la sucursal queda registrada con código SUR

  @HU-17 @RF-04
  Escenario: Rechazar el código de una sucursal existente
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Cuando registro la sucursal Sur
    Entonces se rechaza el código de sucursal duplicado

  @HU-18 @RF-05 @RF-13
  Escenario: Registrar una venta a nombre de una cliente
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Y que Ana Pérez está registrada como cliente
    Cuando vendo un concentrador a Ana Pérez
    Entonces la venta identifica a Ana Pérez

  @HU-18 @RF-05 @RF-13
  Escenario: Rechazar una venta con cliente inexistente
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando vendo a un cliente que no está registrado
    Entonces se rechaza la referencia al cliente

  @HU-19 @RF-06 @RF-07
  Escenario: Clasificar un portátil en Computadoras
    Dado que soy administrador autenticado
    Y que existe la categoría Computadoras
    Cuando registro el portátil en Computadoras
    Entonces se registra el portátil
    Cuando consulto el portátil en el catálogo
    Entonces su categoría es Computadoras

  @HU-19 @RF-06 @RF-07
  Escenario: Rechazar una categoría inexistente al registrar el producto
    Dado que soy administrador autenticado
    Cuando registro el portátil en una categoría inexistente
    Entonces se rechaza la referencia a la categoría

  @HU-20 @RF-08 @RF-11 @RNF-06
  Escenario: Recibir dos portátiles con sus series
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Y que el portátil PC-001 requiere series
    Cuando recibo CLICK-001 y CLICK-002 en Sur
    Entonces la recepción registra dos unidades
    Cuando busco la serie disponible CLICK-001 en Sur
    Entonces encuentro una unidad del portátil en Sur

  @HU-20 @RF-08 @RF-11 @RNF-06
  Escenario: Rechazar una serie ya usada en otra sucursal
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Y que el portátil PC-001 requiere series
    Y que Sur recibió los portátiles CLICK-001 y CLICK-002
    Cuando intento recibir click-001 en Principal
    Entonces se rechaza la serie repetida
    Cuando consulto el saldo del portátil en Principal
    Entonces Principal conserva saldo cero

  @HU-21 @RF-09
  Escenario: Consultar una serie disponible en su sucursal
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Y que el portátil PC-001 requiere series
    Y que Sur recibió los portátiles CLICK-001 y CLICK-002
    Cuando busco la serie disponible CLICK-001 en Sur
    Entonces encuentro una unidad del portátil en Sur

  @HU-21 @RF-09
  Escenario: Buscar una serie desconocida
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Y que el portátil PC-001 requiere series
    Y que Sur recibió los portátiles CLICK-001 y CLICK-002
    Cuando busco la serie NO-EXISTE en Sur
    Entonces no se encuentra ninguna unidad

  @HU-22 @RF-10 @RF-16 @RNF-05
  Escenario: Mantener existencias separadas por sucursal
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Y que el portátil PC-001 requiere series
    Y que Sur recibió los portátiles CLICK-001 y CLICK-002
    Cuando busco la serie disponible CLICK-001 en Sur
    Entonces encuentro una unidad del portátil en Sur
    Cuando vendo el portátil CLICK-001 en Sur
    Entonces la venta queda vinculada a la serie CLICK-001
    Cuando consulto el saldo del portátil en Sur
    Entonces queda una unidad en Sur
    Cuando consulto el saldo del portátil en Principal
    Entonces Principal conserva saldo cero

  @HU-22 @RF-10 @RF-16 @RNF-05
  Escenario: Rechazar una consulta con sucursal inexistente
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Y que el portátil PC-001 requiere series
    Y que Sur recibió los portátiles CLICK-001 y CLICK-002
    Cuando consulto el saldo del portátil en una sucursal inexistente
    Entonces se rechaza la referencia a la sucursal

  @HU-23 @RF-15 @RF-16 @RF-20 @RNF-04 @RNF-06
  Escenario: Vender una unidad serializada disponible
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Y que el portátil PC-001 requiere series
    Y que Sur recibió los portátiles CLICK-001 y CLICK-002
    Cuando busco la serie disponible CLICK-001 en Sur
    Entonces encuentro una unidad del portátil en Sur
    Cuando vendo el portátil CLICK-001 en Sur
    Entonces la venta queda vinculada a la serie CLICK-001
    Cuando busco la serie disponible CLICK-001 en Sur
    Entonces no se encuentra ninguna unidad

  @HU-23 @RF-15 @RF-16 @RF-20 @RNF-04 @RNF-06
  Escenario: Rechazar la segunda venta de una misma serie
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Y que el portátil PC-001 requiere series
    Y que Sur recibió los portátiles CLICK-001 y CLICK-002
    Cuando busco la serie disponible CLICK-001 en Sur
    Entonces encuentro una unidad del portátil en Sur
    Cuando vendo el portátil CLICK-001 en Sur
    Entonces la venta queda vinculada a la serie CLICK-001
    Cuando vendo el portátil CLICK-001 en Sur
    Entonces se rechaza la serie ya vendida
    Cuando consulto el saldo del portátil en Sur
    Entonces queda una unidad en Sur

  @HU-24 @RF-17
  Escenario: Emitir un recibo con serie y total histórico
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Y que el portátil PC-001 requiere series
    Y que Sur recibió los portátiles CLICK-001 y CLICK-002
    Cuando busco la serie disponible CLICK-001 en Sur
    Entonces encuentro una unidad del portátil en Sur
    Cuando vendo el portátil CLICK-001 en Sur
    Entonces la venta queda vinculada a la serie CLICK-001
    Cuando emito el recibo de la venta registrada
    Entonces el recibo conserva la serie del equipo vendido

  @HU-24 @RF-17
  Escenario: Impedir el recibo de una venta inexistente
    Dado que soy administrador autenticado
    Cuando emito un recibo para una venta inexistente
    Entonces el sistema informa que la venta no existe

  @HU-25 @RF-18 @RNF-13
  Escenario: Mantener pendiente la factura sin confirmación fiscal
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Y que Ana Pérez está registrada como cliente
    Y que se registró una venta del concentrador a nombre de Ana Pérez
    Cuando solicito la factura de la venta registrada
    Entonces la factura queda pendiente y sin CUF

  @HU-25 @RF-18 @RNF-13
  Escenario: Impedir la factura de una venta inexistente
    Dado que soy administrador autenticado
    Cuando solicito la factura de una venta inexistente
    Entonces el sistema informa que la venta no existe

  @HU-26 @RF-21
  Escenario: Resumir ingresos y ventas de Sur
    Dado que soy administrador autenticado
    Y que existe la sucursal Sur
    Y que el portátil PC-001 requiere series
    Y que Sur recibió los portátiles CLICK-001 y CLICK-002
    Cuando busco la serie disponible CLICK-001 en Sur
    Entonces encuentro una unidad del portátil en Sur
    Cuando vendo el portátil CLICK-001 en Sur
    Entonces la venta queda vinculada a la serie CLICK-001
    Cuando consulto el reporte de Sur
    Entonces el reporte muestra una venta y dos unidades recibidas

  @HU-26 @RF-21
  Escenario: Rechazar un período con fechas invertidas
    Dado que soy administrador autenticado
    Cuando consulto un reporte cuyo final precede al inicio
    Entonces se informa que la fecha final precede al inicio

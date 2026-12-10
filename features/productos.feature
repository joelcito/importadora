# language: es
Característica: Catálogo de productos

  @HU-04 @RF-07
  Escenario: Dar de alta un producto con saldo inicial cero
    Dado que soy administrador autenticado
    Cuando registro el SKU ups-650 con precio positivo
    Entonces el catálogo guarda UPS-650 con precio de 100 bolivianos y saldo cero

  @HU-04 @RF-07
  Escenario: Rechazar un producto con precio cero
    Dado que soy administrador autenticado
    Cuando registro el SKU ups-650 con precio cero
    Entonces se rechaza el precio

  @HU-05 @RF-07
  Esquema del escenario: Encontrar coincidencias parciales en el catálogo
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Y el producto "UPS-650" con precio 10000, mínimo 2 y stock 0
    Cuando busco en el catálogo "<texto>"
    Entonces encuentro solo el concentrador

    Ejemplos:
      | texto |
      | hub |
      | usb |

  @HU-05 @RF-07
  Escenario: Buscar un producto inexistente
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando busco en el catálogo "IMPRESORA"
    Entonces la búsqueda queda vacía

  @HU-06 @RF-07
  Escenario: Editar los datos comerciales sin cambiar el saldo
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando actualizo el nombre y el precio del concentrador
    Entonces se guardan el nombre y el precio y permanecen dos unidades

  @HU-06 @RF-07
  Escenario: Rechazar un cambio de precio inválido
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando intento fijar el precio del concentrador en cero
    Entonces se rechaza el precio
    Y el producto "HUB-USB" conserva un stock de 2

  @HU-07 @RF-07 @RNF-07
  Escenario: Aceptar un SKU diferente con el mismo prefijo
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando registro un segundo modelo con SKU HUB-USB-2
    Entonces el segundo modelo queda registrado

  @HU-07 @RF-07 @RNF-07
  Escenario: Rechazar SKU duplicado con diferencias de mayúsculas
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando intento registrar otro producto con SKU hub-usb
    Entonces se rechaza el SKU duplicado

  @HU-08 @RF-07
  Escenario: Archivar y restaurar un producto sin stock
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 0
    Cuando archivo el concentrador
    Entonces el producto queda archivado
    Cuando busco en el catálogo "HUB-USB"
    Entonces el concentrador queda fuera del catálogo activo
    Cuando restauro el concentrador
    Entonces el concentrador vuelve al catálogo activo

  @HU-08 @RF-07
  Escenario: Proteger un producto con existencias
    Dado que soy administrador autenticado
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 2
    Cuando archivo el concentrador
    Entonces se rechaza el archivo porque quedan existencias
    Y el producto "HUB-USB" conserva un stock de 2

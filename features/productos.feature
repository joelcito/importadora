# language: es
Característica: Catálogo de productos

  Antecedentes:
    Dado que soy administrador autenticado

  @HU-04
  Escenario: Alta de un producto
    Cuando envío POST a "products" con JSON
      """
      {"sku":"ups-650","name":"UPS 650 VA","price_cents":29990,"minimum_stock":2}
      """
    Entonces la API responde 201
    Y "data.sku" es "UPS-650"
    Y "data.stock" es 0
    Y "data.price_cents" es 29990

  @HU-05
  Escenario: Búsqueda por SKU o nombre
    Dado el producto "HUB-USB" con precio 10000, mínimo 2 y stock 0
    Y el producto "UPS-650" con precio 29990, mínimo 2 y stock 0
    Cuando envío GET a "products?search=hub"
    Entonces la API responde 200
    Y "meta.total" es 1
    Y "data.0.sku" es "HUB-USB"

  @HU-06
  Escenario: Editar los datos de un producto
    Dado el producto "HUB-USB" con precio 10000, mínimo 2 y stock 4
    Cuando envío PATCH a "products/@HUB-USB" con JSON
      """
      {"sku":"HUB-USB","name":"Hub USB actualizado","price_cents":12500,"minimum_stock":3}
      """
    Entonces la API responde 200
    Y "data.name" es "Hub USB actualizado"
    Y "data.stock" es 4
    Y "data.price_cents" es 12500

  @HU-07
  Escenario: SKU duplicado sin distinguir mayúsculas
    Dado el producto "HUB-USB" con precio 10000, mínimo 2 y stock 0
    Cuando envío POST a "products" con JSON
      """
      {"sku":"hub-usb","name":"Duplicado","price_cents":9000,"minimum_stock":1}
      """
    Entonces la API responde 422
    Y hay un error en "sku"

  @HU-08
  Escenario: Archivar y restaurar un producto sin stock
    Dado el producto "HUB-USB" con precio 10000, mínimo 2 y stock 0
    Cuando envío DELETE a "products/@HUB-USB"
    Entonces la API responde 204
    Cuando envío GET a "products?search=HUB-USB"
    Entonces "meta.total" es 0
    Cuando envío GET a "products?archived=1&search=HUB-USB"
    Entonces "meta.total" es 1
    Cuando envío PATCH a "products/@HUB-USB/restore"
    Entonces la API responde 200
    Y "data.deleted_at" es null

  @HU-08
  Escenario: Proteger un producto que tiene existencias
    Dado el producto "HUB-USB" con precio 10000, mínimo 2 y stock 4
    Cuando envío DELETE a "products/@HUB-USB"
    Entonces la API responde 422
    Y el producto "HUB-USB" conserva un stock de 4

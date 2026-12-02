# language: es
Característica: Ventas y descuentos de existencias

  Antecedentes:
    Dado que soy administrador autenticado
    Y el producto "DISCO-SSD" con precio 39990, mínimo 4 y stock 8
    Y el producto "HUB-USB" con precio 10000, mínimo 2 y stock 3

  @HU-11
  Escenario: Venta de dos productos
    Cuando envío POST a "sales" con JSON
      """
      {"customer":"María Quispe","lines":[{"product_id":@DISCO-SSD,"quantity":2},{"product_id":@HUB-USB,"quantity":1}]}
      """
    Entonces la API responde 201
    Y "data.total_cents" es 89980
    Y "data.lines.0.unit_price_cents" es 39990
    Y el producto "DISCO-SSD" conserva un stock de 6
    Y el producto "HUB-USB" conserva un stock de 2

  @HU-12
  Escenario: La falta de stock rechaza la venta completa
    Cuando envío POST a "sales" con JSON
      """
      {"lines":[{"product_id":@DISCO-SSD,"quantity":2},{"product_id":@HUB-USB,"quantity":4}]}
      """
    Entonces la API responde 422
    Y hay un error en "lines.1.quantity"
    Y el producto "DISCO-SSD" conserva un stock de 8
    Y el producto "HUB-USB" conserva un stock de 3
    Cuando envío GET a "sales"
    Entonces "meta.total" es 0

  @HU-11
  Escenario: Rechazar productos repetidos dentro de una venta
    Cuando envío POST a "sales" con JSON
      """
      {"lines":[{"product_id":@HUB-USB,"quantity":1},{"product_id":@HUB-USB,"quantity":2}]}
      """
    Entonces la API responde 422
    Y hay un error en "lines.0.product_id"
    Y el producto "HUB-USB" conserva un stock de 3

  @HU-13
  Escenario: Consultar detalle con precio histórico
    Cuando envío POST a "sales" con JSON
      """
      {"lines":[{"product_id":@HUB-USB,"quantity":2}]}
      """
    Entonces la API responde 201
    Y guardo el identificador como "venta"
    Cuando envío PATCH a "products/@HUB-USB" con JSON
      """
      {"sku":"HUB-USB","name":"Hub USB","price_cents":12000,"minimum_stock":2}
      """
    Entonces la API responde 200
    Cuando envío GET a "sales"
    Entonces "data.0.id" es @venta
    Cuando envío GET a "sales/@venta"
    Entonces "data.lines.0.unit_price_cents" es 10000
    Y "data.total_cents" es 20000

# language: es
Característica: Entradas e inventario

  Antecedentes:
    Dado que soy administrador autenticado

  @HU-09
  Escenario: Registrar una entrada de unidades
    Dado el producto "DISCO-SSD" con precio 39990, mínimo 4 y stock 2
    Cuando envío POST a "stock-entries" con JSON
      """
      {"product_id":@DISCO-SSD,"quantity":6,"note":"Reposición de vitrina"}
      """
    Entonces la API responde 201
    Y "data.quantity" es 6
    Y "data.note" es "Reposición de vitrina"
    Y "data.user_id" está presente
    Y "data.created_at" está presente
    Y el producto "DISCO-SSD" conserva un stock de 8

  @HU-10
  Esquema del escenario: Rechazar cantidades inválidas
    Dado el producto "DISCO-SSD" con precio 39990, mínimo 4 y stock 2
    Cuando envío POST a "stock-entries" con JSON
      """
      {"product_id":@DISCO-SSD,"quantity":<cantidad>}
      """
    Entonces la API responde 422
    Y hay un error en "quantity"
    Y el producto "DISCO-SSD" conserva un stock de 2

    Ejemplos:
      | cantidad |
      | 0        |
      | -3       |
      | 1.5      |

  @HU-14
  Escenario: Filtrar productos en el mínimo
    Dado el producto "DISCO-SSD" con precio 39990, mínimo 4 y stock 4
    Y el producto "HUB-USB" con precio 8990, mínimo 3 y stock 5
    Y el producto "UPS-650" con precio 29990, mínimo 2 y stock 0
    Cuando envío GET a "inventory?state=low"
    Entonces la API responde 200
    Y "meta.total" es 2
    Cuando envío GET a "inventory?state=out"
    Entonces "meta.total" es 1
    Y "data.0.sku" es "UPS-650"

  @HU-15
  Escenario: Consultar entradas y salidas de un producto
    Dado el producto "DISCO-SSD" con precio 39990, mínimo 4 y stock 9
    Cuando envío POST a "sales" con JSON
      """
      {"lines":[{"product_id":@DISCO-SSD,"quantity":3}]}
      """
    Entonces la API responde 201
    Cuando envío GET a "inventory/@DISCO-SSD"
    Entonces la API responde 200
    Y "product.stock" es 6
    Y "entries.data.0.quantity" es 9
    Y "sales.data.0.quantity" es 3

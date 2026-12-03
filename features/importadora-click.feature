# language: es
Característica: Módulos de Importadora Click

  Antecedentes:
    Dado que soy administrador autenticado

  @HU-17 @HU-19
  Escenario: Crear una sucursal y clasificar un producto
    Cuando envío POST a "branches" con JSON
      """
      {"name":"Sucursal Sur","code":"SUR"}
      """
    Entonces la API responde 201
    Cuando envío POST a "categories" con JSON
      """
      {"name":"Computadoras"}
      """
    Entonces la API responde 201
    Y guardo el identificador como "categoria"
    Cuando envío POST a "products" con JSON
      """
      {"sku":"PC-001","name":"Portátil","category_id":@categoria,"minimum_stock":1,"price_cents":120000}
      """
    Entonces la API responde 201
    Cuando envío GET a "products?search=PC-001"
    Entonces "data.0.category.name" es "Computadoras"

  @HU-20 @HU-21 @HU-22 @HU-23 @HU-24 @HU-26
  Escenario: Vender un equipo serializado desde su sucursal
    Cuando envío POST a "branches" con JSON
      """
      {"name":"Sucursal Sur","code":"SUR"}
      """
    Entonces la API responde 201
    Y guardo el identificador como "sur"
    Cuando envío POST a "products" con JSON
      """
      {"sku":"PC-001","name":"Portátil","requires_serial":true,"minimum_stock":1,"price_cents":120000}
      """
    Entonces la API responde 201
    Y guardo el identificador como "producto"
    Cuando envío POST a "stock-entries" con JSON
      """
      {"branch_id":@sur,"product_id":@producto,"quantity":2,"serials":["CLICK-001","CLICK-002"]}
      """
    Entonces la API responde 201
    Cuando envío POST a "stock-entries" con JSON
      """
      {"product_id":@producto,"quantity":1,"serials":["click-001"]}
      """
    Entonces la API responde 422
    Cuando envío GET a "series?branch_id=@sur&state=available&search=CLICK-001"
    Entonces "meta.total" es 1
    Y guardo "data.0.id" como "unidad"
    Cuando envío POST a "sales" con JSON
      """
      {"branch_id":@sur,"lines":[{"product_id":@producto,"quantity":1,"serial_unit_ids":[@unidad]}]}
      """
    Entonces la API responde 201
    Y "data.lines.0.serial_units.0.serial" es "CLICK-001"
    Y guardo el identificador como "venta"
    Cuando envío POST a "sales" con JSON
      """
      {"branch_id":@sur,"lines":[{"product_id":@producto,"quantity":1,"serial_unit_ids":[@unidad]}]}
      """
    Entonces la API responde 422
    Cuando envío GET a "inventory/@producto?branch_id=@sur"
    Entonces "product.stock" es 1
    Cuando envío GET a "inventory/@producto"
    Entonces "product.stock" es 0
    Cuando envío POST a "sales/@venta/receipt"
    Entonces la API responde 201
    Y "data.details.lines.0.serials.0" es "CLICK-001"
    Cuando envío GET a "reports?branch_id=@sur"
    Entonces "data.0.sales" es 1
    Y "data.0.units_received" es 2

  @HU-18 @HU-25
  Escenario: Asociar cliente y conservar una factura pendiente de confirmación
    Dado el producto "HUB-USB" con precio 2000, mínimo 1 y stock 2
    Cuando envío POST a "customers" con JSON
      """
      {"name":"Ana Pérez","document":"DEMO"}
      """
    Entonces la API responde 201
    Y guardo el identificador como "cliente"
    Cuando envío POST a "sales" con JSON
      """
      {"customer_id":@cliente,"lines":[{"product_id":@HUB-USB,"quantity":1}]}
      """
    Entonces la API responde 201
    Y "data.customer" es "Ana Pérez"
    Y guardo el identificador como "venta"
    Cuando envío POST a "sales/@venta/invoice"
    Entonces la API responde 201
    Y "data.status" es "pending"
    Y "data.cuf" es null

  @HU-27
  Escenario: El vendedor accede a ventas sin acceso a roles
    Cuando envío POST a "roles" con JSON
      """
      {"name":"Vendedor temporal","permissions":["sell"]}
      """
    Entonces la API responde 201
    Y guardo el identificador como "rol"
    Cuando envío POST a "users" con JSON
      """
      {"name":"Vendedor temporal","email":"vendedor@example.test","password":"BddVendedor2026","role_id":@rol}
      """
    Entonces la API responde 201
    Cuando envío DELETE a "session"
    Entonces la API responde 204
    Cuando envío POST a "login" con JSON
      """
      {"email":"vendedor@example.test","password":"BddVendedor2026"}
      """
    Entonces la API responde 200
    Cuando envío GET a "sales"
    Entonces la API responde 200
    Cuando envío GET a "roles"
    Entonces la API responde 403

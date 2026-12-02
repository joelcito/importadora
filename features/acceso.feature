# language: es
Característica: Acceso y administración

  @HU-01
  Escenario: Inicio de sesión válido
    Cuando inicio sesión como administrador
    Entonces la API responde 200
    Y "data.role.name" es "Administrador"

  @HU-01
  Escenario: Rechazar una contraseña incorrecta
    Cuando intento iniciar sesión con contraseña incorrecta
    Entonces la API responde 422

  @HU-02
  Escenario: Consulta sin sesión
    Dado que no he iniciado sesión
    Cuando envío GET a "products"
    Entonces la API responde 401

  @HU-03
  Escenario: Cerrar una sesión activa
    Dado que soy administrador autenticado
    Cuando envío DELETE a "session"
    Entonces la API responde 204
    Cuando envío GET a "inventory"
    Entonces la API responde 401

  @HU-16
  Escenario: Crear un rol y un usuario asociado
    Dado que soy administrador autenticado
    Cuando envío POST a "roles" con JSON
      """
      {"name":"Ayudante de almacén"}
      """
    Entonces la API responde 201
    Y guardo el identificador como "rol"
    Cuando envío POST a "users" con JSON
      """
      {"name":"Ayudante","email":"ayudante@example.test","password":"PruebaSegura2026","role_id":@rol}
      """
    Entonces la API responde 201
    Y "data.role.name" es "Ayudante de almacén"

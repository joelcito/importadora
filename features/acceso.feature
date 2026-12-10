# language: es
Característica: Acceso y administración

  @HU-01 @RF-01 @RNF-01
  Escenario: Inicio de sesión válido
    Dado que no he iniciado sesión
    Cuando inicio sesión como administrador
    Entonces accedo al panel con el rol Administrador

  @HU-01 @RF-01 @RNF-01
  Escenario: Rechazar una contraseña incorrecta
    Dado que no he iniciado sesión
    Cuando intento iniciar sesión con contraseña incorrecta
    Entonces se rechazan las credenciales

  @HU-02 @RF-01 @RNF-01 @RNF-02
  Escenario: Consultar productos con permiso
    Dado que soy administrador autenticado
    Cuando consulto el catálogo de productos
    Entonces el catálogo está disponible

  @HU-02 @RF-01 @RNF-01 @RNF-02
  Escenario: Bloquear una consulta sin sesión
    Dado que no he iniciado sesión
    Cuando consulto el catálogo de productos
    Entonces se exige iniciar sesión

  @HU-03 @RF-01 @RNF-01
  Escenario: Cerrar una sesión activa
    Dado que soy administrador autenticado
    Cuando cierro mi sesión
    Entonces mi sesión queda cerrada
    Cuando consulto el catálogo de productos
    Entonces se exige iniciar sesión

  @HU-03 @RF-01 @RNF-01
  Escenario: Intentar cerrar una sesión inexistente
    Dado que no he iniciado sesión
    Cuando cierro mi sesión
    Entonces se exige iniciar sesión

  @HU-16 @RF-02 @RF-03 @RNF-02
  Escenario: Crear un usuario con rol asignado
    Dado que soy administrador autenticado
    Y que existe el rol Ayudante de almacén
    Cuando registro al ayudante con su rol
    Entonces la cuenta queda vinculada al rol Ayudante de almacén

  @HU-16 @RF-02 @RF-03 @RNF-02
  Escenario: Rechazar un correo de usuario duplicado
    Dado que soy administrador autenticado
    Y que existe el rol Ayudante de almacén
    Y que existe una cuenta para el ayudante
    Cuando registro al ayudante con su rol
    Entonces se rechaza el correo duplicado

  @HU-27 @RF-03 @RNF-02
  Escenario: Permitir al vendedor consultar sus operaciones
    Dado que soy administrador autenticado
    Y que existe un rol con permiso de venta
    Y que tengo una cuenta de vendedor
    Y que inicié sesión como vendedor
    Cuando consulto el historial de ventas
    Entonces se muestra el historial de ventas

  @HU-27 @RF-03 @RNF-02
  Escenario: Denegar al vendedor la administración de roles
    Dado que soy administrador autenticado
    Y que existe un rol con permiso de venta
    Y que tengo una cuenta de vendedor
    Y que inicié sesión como vendedor
    Cuando consulto los roles del comercio
    Entonces se deniega la consulta de roles

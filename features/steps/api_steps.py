import json
import os
import re
from http.cookiejar import CookieJar
from urllib.error import HTTPError
from urllib.parse import urlencode
from urllib.request import HTTPCookieProcessor, ProxyHandler, Request, build_opener

from behave import given, then, when


def substitute(context, value):
    return re.sub(r"(?<![\w.])@([\w-]+)", lambda match: str(context.ids[match[1]]), value)


def request(context, method, path, payload=None):
    headers = {"Accept": "application/json"}
    if method != "GET":
        code, result = request(context, "GET", "csrf")
        assert code == 200, f"CSRF: {code} {result}"
        headers["X-CSRF-TOKEN"] = result["token"]
    body = None
    if payload is not None:
        headers["Content-Type"] = "application/json"
        body = json.dumps(payload).encode("utf-8")

    url = os.environ["IMPORTADORA_BDD_URL"].rstrip("/") + "/api/v1/" + path
    try:
        with context.client.open(Request(url, body, headers, method=method), timeout=8) as response:
            status, raw = response.status, response.read()
    except HTTPError as error:
        status, raw = error.code, error.read()

    return status, json.loads(raw) if raw else None


def store(context, method, path, payload=None):
    context.status, context.result = request(context, method, path, payload)


def login(context, password):
    store(context, "POST", "login", {
        "email": os.environ["IMPORTADORA_BDD_EMAIL"],
        "password": password,
    })


def field(item, path):
    for key in path.split("."):
        item = item[int(key)] if isinstance(item, list) else item[key]
    return item


@given("que no he iniciado sesión")
def without_session(context):
    context.client = build_opener(ProxyHandler({}), HTTPCookieProcessor(CookieJar()))


@given("que soy administrador autenticado")
def administrator(context):
    login_success(context)
    expect_status(context, 200)


@when("inicio sesión como administrador")
def login_success(context):
    login(context, os.environ["IMPORTADORA_BDD_PASSWORD"])


@when("intento iniciar sesión con contraseña incorrecta")
def login_failure(context):
    login(context, "incorrecta2026")


@given('el producto "{sku}" con precio {price:d}, mínimo {minimum:d} y stock {stock:d}')
def create_product(context, sku, price, minimum, stock):
    status, result = request(context, "POST", "products", {
        "sku": sku,
        "name": sku,
        "price_cents": price,
        "minimum_stock": minimum,
    })
    assert status == 201, result
    product_id = context.ids[sku] = result["data"]["id"]
    if stock:
        status, result = request(context, "POST", "stock-entries", {
            "product_id": product_id,
            "quantity": stock,
        })
        assert status == 201, result


def expect_status(context, status):
    assert context.status == status, f"Esperado {status}; recibido {context.status}: {context.result}"


def expect_value(context, path, expected):
    value = field(context.result, path)
    assert value == json.loads(substitute(context, expected)), f"{path} contiene {value!r}"


def expect_present(context, path):
    assert field(context.result, path) is not None


def expect_validation(context, name):
    assert name in context.result["errors"], context.result


def save_id(context, name):
    context.ids[name] = context.result["data"]["id"]


@then('el producto "{sku}" conserva un stock de {quantity:d}')
def expect_inventory(context, sku, quantity):
    status, result = request(context, "GET", f"inventory/{context.ids[sku]}")
    assert status == 200, result
    assert result["product"]["stock"] == quantity, result

def save_field(context, path, name):
    context.ids[name] = field(context.result, path)


@when("consulto el catálogo de productos")
def consulto_el_catalogo_de_productos(context):
    store(context, "GET", substitute(context, "products"))


@when("consulto los movimientos del concentrador")
def consulto_los_movimientos_del_concentrador(context):
    store(context, "GET", substitute(context, "inventory/@HUB-USB"))


@given("que se registró una venta del concentrador")
def que_se_registro_una_venta_del_concentrador(context):
    store(context, "POST", substitute(context, "sales"), json.loads(substitute(context, "{\"lines\":[{\"product_id\":@HUB-USB,\"quantity\":1}]}")))
    expect_status(context, 201)
    save_id(context, "venta")


@then("el sistema informa que la venta no existe")
def el_sistema_informa_que_la_venta_no_existe(context):
    expect_status(context, 404)


@then("el catálogo está disponible")
def el_catalogo_esta_disponible(context):
    expect_status(context, 200)


@then("accedo al panel con el rol Administrador")
def accedo_al_panel_con_el_rol_administrador(context):
    expect_status(context, 200)
    expect_value(context, "data.role.name", "\"Administrador\"")


@then("se rechazan las credenciales")
def se_rechazan_las_credenciales(context):
    expect_status(context, 422)


@then("se exige iniciar sesión")
def se_exige_iniciar_sesion(context):
    expect_status(context, 401)


@when("cierro mi sesión")
def cierro_mi_sesion(context):
    store(context, "DELETE", substitute(context, "session"))


@then("mi sesión queda cerrada")
def mi_sesion_queda_cerrada(context):
    expect_status(context, 204)


@given("que existe el rol Ayudante de almacén")
def que_existe_el_rol_ayudante_de_almacen(context):
    store(context, "POST", substitute(context, "roles"), json.loads(substitute(context, "{\"name\":\"Ayudante de almacén\"}")))
    expect_status(context, 201)
    save_id(context, "rol")


@when("registro al ayudante con su rol")
def registro_al_ayudante_con_su_rol(context):
    store(context, "POST", substitute(context, "users"), json.loads(substitute(context, "{\"name\":\"Ayudante\",\"email\":\"ayudante@example.test\",\"password\":\"PruebaSegura2026\",\"role_id\":@rol}")))


@then("la cuenta queda vinculada al rol Ayudante de almacén")
def la_cuenta_queda_vinculada_al_rol_ayudante_de_almacen(context):
    expect_status(context, 201)
    expect_value(context, "data.role.name", "\"Ayudante de almacén\"")


@given("que existe una cuenta para el ayudante")
def que_existe_una_cuenta_para_el_ayudante(context):
    store(context, "POST", substitute(context, "users"), json.loads(substitute(context, "{\"name\":\"Ayudante\",\"email\":\"ayudante@example.test\",\"password\":\"PruebaSegura2026\",\"role_id\":@rol}")))
    expect_status(context, 201)


@then("se rechaza el correo duplicado")
def se_rechaza_el_correo_duplicado(context):
    expect_status(context, 422)
    expect_validation(context, "email")


@given("que existe un rol con permiso de venta")
def que_existe_un_rol_con_permiso_de_venta(context):
    store(context, "POST", substitute(context, "roles"), json.loads(substitute(context, "{\"name\":\"Vendedor de mostrador\",\"permissions\":[\"sell\"]}")))
    expect_status(context, 201)
    save_id(context, "rol")


@given("que tengo una cuenta de vendedor")
def que_tengo_una_cuenta_de_vendedor(context):
    store(context, "POST", substitute(context, "users"), json.loads(substitute(context, "{\"name\":\"Ayudante\",\"email\":\"ayudante@example.test\",\"password\":\"PruebaSegura2026\",\"role_id\":@rol}")))
    expect_status(context, 201)


@given("que inicié sesión como vendedor")
def que_inicie_sesion_como_vendedor(context):
    without_session(context)
    store(context, "POST", "login", {"email": "ayudante@example.test", "password": "PruebaSegura2026"})
    expect_status(context, 200)


@when("consulto el historial de ventas")
def consulto_el_historial_de_ventas(context):
    store(context, "GET", substitute(context, "sales"))


@then("se muestra el historial de ventas")
def se_muestra_el_historial_de_ventas(context):
    expect_status(context, 200)


@when("consulto los roles del comercio")
def consulto_los_roles_del_comercio(context):
    store(context, "GET", substitute(context, "roles"))


@then("se deniega la consulta de roles")
def se_deniega_la_consulta_de_roles(context):
    expect_status(context, 403)


@when("registro el SKU ups-650 con precio positivo")
def registro_el_sku_ups_650_con_precio_positivo(context):
    store(context, "POST", substitute(context, "products"), json.loads(substitute(context, "{\"sku\":\"ups-650\",\"name\":\"ups-650\",\"price_cents\":10000,\"minimum_stock\":2}")))


@then("el catálogo guarda UPS-650 con precio de 100 bolivianos y saldo cero")
def el_catalogo_guarda_ups_650_con_precio_de_100_bolivianos_y_saldo_cero(context):
    expect_status(context, 201)
    expect_value(context, "data.sku", "\"UPS-650\"")
    expect_value(context, "data.stock", "0")
    expect_value(context, "data.price_cents", "10000")


@when("registro el SKU ups-650 con precio cero")
def registro_el_sku_ups_650_con_precio_cero(context):
    store(context, "POST", substitute(context, "products"), json.loads(substitute(context, "{\"sku\":\"ups-650\",\"name\":\"ups-650\",\"price_cents\":0,\"minimum_stock\":2}")))


@then("se rechaza el precio")
def se_rechaza_el_precio(context):
    expect_status(context, 422)
    expect_validation(context, "price_cents")


@when("busco en el catálogo \"{texto}\"")
def busco_en_el_catalogo_texto(context, texto):
    store(context, "GET", "products?" + urlencode({"search": texto}))


@then("encuentro solo el concentrador")
def encuentro_solo_el_concentrador(context):
    expect_status(context, 200)
    expect_value(context, "meta.total", "1")
    expect_value(context, "data.0.sku", "\"HUB-USB\"")


@then("la búsqueda queda vacía")
def la_busqueda_queda_vacia(context):
    expect_status(context, 200)
    expect_value(context, "meta.total", "0")


@when("actualizo el nombre y el precio del concentrador")
def actualizo_el_nombre_y_el_precio_del_concentrador(context):
    store(context, "PATCH", substitute(context, "products/@HUB-USB"), json.loads(substitute(context, "{\"sku\":\"HUB-USB\",\"name\":\"Concentrador actualizado\",\"price_cents\":12500,\"minimum_stock\":2}")))


@then("se guardan el nombre y el precio y permanecen dos unidades")
def se_guardan_el_nombre_y_el_precio_y_permanecen_dos_unidades(context):
    expect_status(context, 200)
    expect_value(context, "data.name", "\"Concentrador actualizado\"")
    expect_value(context, "data.stock", "2")
    expect_value(context, "data.price_cents", "12500")


@when("intento fijar el precio del concentrador en cero")
def intento_fijar_el_precio_del_concentrador_en_cero(context):
    store(context, "PATCH", substitute(context, "products/@HUB-USB"), json.loads(substitute(context, "{\"sku\":\"HUB-USB\",\"name\":\"HUB-USB\",\"price_cents\":0,\"minimum_stock\":2}")))


@when("registro un segundo modelo con SKU HUB-USB-2")
def registro_un_segundo_modelo_con_sku_hub_usb_2(context):
    store(context, "POST", substitute(context, "products"), json.loads(substitute(context, "{\"sku\":\"HUB-USB-2\",\"name\":\"HUB-USB-2\",\"price_cents\":10000,\"minimum_stock\":2}")))


@then("el segundo modelo queda registrado")
def el_segundo_modelo_queda_registrado(context):
    expect_status(context, 201)
    expect_value(context, "data.sku", "\"HUB-USB-2\"")


@when("intento registrar otro producto con SKU hub-usb")
def intento_registrar_otro_producto_con_sku_hub_usb(context):
    store(context, "POST", substitute(context, "products"), json.loads(substitute(context, "{\"sku\":\"hub-usb\",\"name\":\"hub-usb\",\"price_cents\":10000,\"minimum_stock\":2}")))


@then("se rechaza el SKU duplicado")
def se_rechaza_el_sku_duplicado(context):
    expect_status(context, 422)
    expect_validation(context, "sku")


@when("archivo el concentrador")
def archivo_el_concentrador(context):
    store(context, "DELETE", substitute(context, "products/@HUB-USB"))


@then("el producto queda archivado")
def el_producto_queda_archivado(context):
    expect_status(context, 204)


@then("el concentrador queda fuera del catálogo activo")
def el_concentrador_queda_fuera_del_catalogo_activo(context):
    expect_status(context, 200)
    expect_value(context, "meta.total", "0")


@when("restauro el concentrador")
def restauro_el_concentrador(context):
    store(context, "PATCH", substitute(context, "products/@HUB-USB/restore"))


@then("el concentrador vuelve al catálogo activo")
def el_concentrador_vuelve_al_catalogo_activo(context):
    expect_status(context, 200)
    expect_value(context, "data.deleted_at", "null")


@then("se rechaza el archivo porque quedan existencias")
def se_rechaza_el_archivo_porque_quedan_existencias(context):
    expect_status(context, 422)


@when("recibo {cantidad} unidades del concentrador")
def recibo_cantidad_unidades_del_concentrador(context, cantidad):
    store(context, "POST", "stock-entries", {"product_id": context.ids["HUB-USB"], "quantity": json.loads(cantidad)})


@then("la entrada queda registrada con responsable y fecha")
def la_entrada_queda_registrada_con_responsable_y_fecha(context):
    expect_status(context, 201)
    expect_present(context, "data.user_id")
    expect_present(context, "data.created_at")


@then("se rechaza la cantidad de entrada")
def se_rechaza_la_cantidad_de_entrada(context):
    expect_status(context, 422)
    expect_validation(context, "quantity")


@when("recibo seis concentradores con la nota Reposición de vitrina")
def recibo_seis_concentradores_con_la_nota_reposicion_de_vitrina(context):
    store(context, "POST", substitute(context, "stock-entries"), json.loads(substitute(context, "{\"product_id\":@HUB-USB,\"quantity\":6,\"note\":\"Reposición de vitrina\"}")))


@then("se registran seis unidades con la nota, fecha y responsable")
def se_registran_seis_unidades_con_la_nota_fecha_y_responsable(context):
    expect_status(context, 201)
    expect_value(context, "data.quantity", "6")
    expect_value(context, "data.note", "\"Reposición de vitrina\"")
    expect_present(context, "data.user_id")
    expect_present(context, "data.created_at")


@when("filtro productos con nivel bajo")
def filtro_productos_con_nivel_bajo(context):
    store(context, "GET", substitute(context, "inventory?state=low"))


@then("solo aparecen los productos con saldo bajo o agotado")
def solo_aparecen_los_productos_con_saldo_bajo_o_agotado(context):
    expect_status(context, 200)
    expect_value(context, "meta.total", "2")


@when("filtro productos agotados")
def filtro_productos_agotados(context):
    store(context, "GET", substitute(context, "inventory?state=out"))


@then("solo aparece el UPS agotado")
def solo_aparece_el_ups_agotado(context):
    expect_status(context, 200)
    expect_value(context, "meta.total", "1")
    expect_value(context, "data.0.sku", "\"UPS-650\"")


@then("el filtro no devuelve productos")
def el_filtro_no_devuelve_productos(context):
    expect_status(context, 200)
    expect_value(context, "meta.total", "0")


@then("constan dos unidades recibidas, una vendida y una disponible")
def constan_dos_unidades_recibidas_una_vendida_y_una_disponible(context):
    expect_status(context, 200)
    expect_value(context, "product.stock", "1")
    expect_value(context, "entries.data.0.quantity", "2")
    expect_value(context, "sales.data.0.quantity", "1")


@when("consulto los movimientos de un producto inexistente")
def consulto_los_movimientos_de_un_producto_inexistente(context):
    store(context, "GET", substitute(context, "inventory/99999"))


@then("el sistema informa que el producto no existe")
def el_sistema_informa_que_el_producto_no_existe(context):
    expect_status(context, 404)


@when("vendo un concentrador y dos discos")
def vendo_un_concentrador_y_dos_discos(context):
    store(context, "POST", substitute(context, "sales"), json.loads(substitute(context, "{\"lines\":[{\"product_id\":@HUB-USB,\"quantity\":1},{\"product_id\":@DISCO-SSD,\"quantity\":2}]}")))


@then("la venta guarda las dos líneas y suma 300 bolivianos")
def la_venta_guarda_las_dos_lineas_y_suma_300_bolivianos(context):
    expect_status(context, 201)
    expect_value(context, "data.total_cents", "30000")
    assert len(context.result["data"]["lines"]) == 2


@when("vendo el concentrador en dos líneas de la misma venta")
def vendo_el_concentrador_en_dos_lineas_de_la_misma_venta(context):
    store(context, "POST", substitute(context, "sales"), json.loads(substitute(context, "{\"lines\":[{\"product_id\":@HUB-USB,\"quantity\":1},{\"product_id\":@HUB-USB,\"quantity\":1}]}")))


@then("se informa que la primera línea repite un producto")
def se_informa_que_la_primera_linea_repite_un_producto(context):
    expect_status(context, 422)
    expect_validation(context, "lines.0.product_id")


@when("vendo los dos concentradores disponibles")
def vendo_los_dos_concentradores_disponibles(context):
    store(context, "POST", substitute(context, "sales"), json.loads(substitute(context, "{\"lines\":[{\"product_id\":@HUB-USB,\"quantity\":2}]}")))


@then("se registra la venta por 200 bolivianos")
def se_registra_la_venta_por_200_bolivianos(context):
    expect_status(context, 201)
    expect_value(context, "data.total_cents", "20000")


@when("vendo dos discos y tres concentradores")
def vendo_dos_discos_y_tres_concentradores(context):
    store(context, "POST", substitute(context, "sales"), json.loads(substitute(context, "{\"lines\":[{\"product_id\":@DISCO-SSD,\"quantity\":2},{\"product_id\":@HUB-USB,\"quantity\":3}]}")))


@then("se informa que faltan concentradores")
def se_informa_que_faltan_concentradores(context):
    expect_status(context, 422)
    expect_validation(context, "lines.1.quantity")


@then("no aparece ninguna venta parcial")
def no_aparece_ninguna_venta_parcial(context):
    expect_status(context, 200)
    expect_value(context, "meta.total", "0")


@when("consulto el detalle de la venta registrada")
def consulto_el_detalle_de_la_venta_registrada(context):
    store(context, "GET", substitute(context, "sales/@venta"))


@then("el historial contiene una venta")
def el_historial_contiene_una_venta(context):
    expect_status(context, 200)
    expect_value(context, "meta.total", "1")


@then("se guardan el nombre y el precio y permanece una unidad")
def se_guardan_el_nombre_y_el_precio_y_permanece_una_unidad(context):
    expect_status(context, 200)
    expect_value(context, "data.name", "\"Concentrador actualizado\"")
    expect_value(context, "data.stock", "1")
    expect_value(context, "data.price_cents", "12500")


@then("el detalle conserva el precio original de 100 bolivianos")
def el_detalle_conserva_el_precio_original_de_100_bolivianos(context):
    expect_status(context, 200)
    expect_value(context, "data.lines.0.unit_price_cents", "10000")


@when("consulto el detalle de una venta inexistente")
def consulto_el_detalle_de_una_venta_inexistente(context):
    store(context, "GET", substitute(context, "sales/99999"))


@given("que existe la sucursal Sur")
def que_existe_la_sucursal_sur(context):
    store(context, "POST", substitute(context, "branches"), json.loads(substitute(context, "{\"name\":\"Sucursal Sur\",\"code\":\"SUR\"}")))
    expect_status(context, 201)
    save_id(context, "sur")


@given("que el portátil PC-001 requiere series")
def que_el_portatil_pc_001_requiere_series(context):
    store(context, "POST", substitute(context, "products"), json.loads(substitute(context, "{\"sku\":\"PC-001\",\"name\":\"Portátil\",\"requires_serial\":true,\"minimum_stock\":1,\"price_cents\":120000}")))
    expect_status(context, 201)
    save_id(context, "producto")


@given("que Sur recibió los portátiles CLICK-001 y CLICK-002")
def que_sur_recibio_los_portatiles_click_001_y_click_002(context):
    store(context, "POST", substitute(context, "stock-entries"), json.loads(substitute(context, "{\"branch_id\":@sur,\"product_id\":@producto,\"quantity\":2,\"serials\":[\"CLICK-001\",\"CLICK-002\"]}")))
    expect_status(context, 201)


@given("que Ana Pérez está registrada como cliente")
def que_ana_perez_esta_registrada_como_cliente(context):
    store(context, "POST", substitute(context, "customers"), json.loads(substitute(context, "{\"name\":\"Ana Pérez\",\"document\":\"DEMO\"}")))
    expect_status(context, 201)
    save_id(context, "cliente")


@when("busco la serie disponible CLICK-001 en Sur")
def busco_la_serie_disponible_click_001_en_sur(context):
    store(context, "GET", substitute(context, "series?branch_id=@sur&state=available&search=CLICK-001"))


@then("encuentro una unidad del portátil en Sur")
def encuentro_una_unidad_del_portatil_en_sur(context):
    expect_status(context, 200)
    expect_value(context, "meta.total", "1")
    expect_value(context, "data.0.serial", "\"CLICK-001\"")
    save_field(context, "data.0.id", "unidad")


@when("vendo el portátil CLICK-001 en Sur")
def vendo_el_portatil_click_001_en_sur(context):
    store(context, "POST", substitute(context, "sales"), json.loads(substitute(context, "{\"branch_id\":@sur,\"lines\":[{\"product_id\":@producto,\"quantity\":1,\"serial_unit_ids\":[@unidad]}]}")))


@then("la venta queda vinculada a la serie CLICK-001")
def la_venta_queda_vinculada_a_la_serie_click_001(context):
    expect_status(context, 201)
    expect_value(context, "data.lines.0.serial_units.0.serial", "\"CLICK-001\"")
    save_id(context, "venta")


@when("consulto el saldo del portátil en Sur")
def consulto_el_saldo_del_portatil_en_sur(context):
    store(context, "GET", substitute(context, "inventory/@producto?branch_id=@sur"))


@when("consulto el saldo del portátil en Principal")
def consulto_el_saldo_del_portatil_en_principal(context):
    store(context, "GET", substitute(context, "inventory/@producto"))


@then("queda una unidad en Sur")
def queda_una_unidad_en_sur(context):
    expect_status(context, 200)
    expect_value(context, "product.stock", "1")


@when("registro la sucursal Sur")
def registro_la_sucursal_sur(context):
    store(context, "POST", substitute(context, "branches"), json.loads(substitute(context, "{\"name\":\"Sucursal Sur\",\"code\":\"SUR\"}")))


@then("la sucursal queda registrada con código SUR")
def la_sucursal_queda_registrada_con_codigo_sur(context):
    expect_status(context, 201)
    expect_value(context, "data.code", "\"SUR\"")


@then("se rechaza el código de sucursal duplicado")
def se_rechaza_el_codigo_de_sucursal_duplicado(context):
    expect_status(context, 422)
    expect_validation(context, "code")


@when("vendo un concentrador a Ana Pérez")
def vendo_un_concentrador_a_ana_perez(context):
    store(context, "POST", substitute(context, "sales"), json.loads(substitute(context, "{\"customer_id\":@cliente,\"lines\":[{\"product_id\":@HUB-USB,\"quantity\":1}]}")))


@then("la venta identifica a Ana Pérez")
def la_venta_identifica_a_ana_perez(context):
    expect_status(context, 201)
    expect_value(context, "data.customer", "\"Ana Pérez\"")


@when("vendo a un cliente que no está registrado")
def vendo_a_un_cliente_que_no_esta_registrado(context):
    store(context, "POST", substitute(context, "sales"), json.loads(substitute(context, "{\"customer_id\":99999,\"lines\":[{\"product_id\":@HUB-USB,\"quantity\":1}]}")))


@then("se rechaza la referencia al cliente")
def se_rechaza_la_referencia_al_cliente(context):
    expect_status(context, 422)
    expect_validation(context, "customer_id")


@given("que existe la categoría Computadoras")
def que_existe_la_categoria_computadoras(context):
    store(context, "POST", substitute(context, "categories"), json.loads(substitute(context, "{\"name\":\"Computadoras\"}")))
    expect_status(context, 201)
    save_id(context, "categoria")


@when("registro el portátil en Computadoras")
def registro_el_portatil_en_computadoras(context):
    store(context, "POST", substitute(context, "products"), json.loads(substitute(context, "{\"sku\":\"PC-001\",\"name\":\"Portátil\",\"requires_serial\":true,\"minimum_stock\":1,\"price_cents\":120000,\"category_id\":@categoria}")))


@then("se registra el portátil")
def se_registra_el_portatil(context):
    expect_status(context, 201)


@when("consulto el portátil en el catálogo")
def consulto_el_portatil_en_el_catalogo(context):
    store(context, "GET", substitute(context, "products?search=PC-001"))


@then("su categoría es Computadoras")
def su_categoria_es_computadoras(context):
    expect_status(context, 200)
    expect_value(context, "data.0.category.name", "\"Computadoras\"")


@when("registro el portátil en una categoría inexistente")
def registro_el_portatil_en_una_categoria_inexistente(context):
    store(context, "POST", substitute(context, "products"), json.loads(substitute(context, "{\"sku\":\"PC-001\",\"name\":\"Portátil\",\"requires_serial\":true,\"minimum_stock\":1,\"price_cents\":120000,\"category_id\":99999}")))


@then("se rechaza la referencia a la categoría")
def se_rechaza_la_referencia_a_la_categoria(context):
    expect_status(context, 422)
    expect_validation(context, "category_id")


@when("recibo CLICK-001 y CLICK-002 en Sur")
def recibo_click_001_y_click_002_en_sur(context):
    store(context, "POST", substitute(context, "stock-entries"), json.loads(substitute(context, "{\"branch_id\":@sur,\"product_id\":@producto,\"quantity\":2,\"serials\":[\"CLICK-001\",\"CLICK-002\"]}")))


@then("la recepción registra dos unidades")
def la_recepcion_registra_dos_unidades(context):
    expect_status(context, 201)
    expect_value(context, "data.quantity", "2")


@when("intento recibir click-001 en Principal")
def intento_recibir_click_001_en_principal(context):
    store(context, "POST", substitute(context, "stock-entries"), json.loads(substitute(context, "{\"product_id\":@producto,\"quantity\":1,\"serials\":[\"click-001\"]}")))


@then("se rechaza la serie repetida")
def se_rechaza_la_serie_repetida(context):
    expect_status(context, 422)


@then("Principal conserva saldo cero")
def principal_conserva_saldo_cero(context):
    expect_status(context, 200)
    expect_value(context, "product.stock", "0")


@when("busco la serie NO-EXISTE en Sur")
def busco_la_serie_no_existe_en_sur(context):
    store(context, "GET", substitute(context, "series?branch_id=@sur&state=available&search=NO-EXISTE"))


@then("no se encuentra ninguna unidad")
def no_se_encuentra_ninguna_unidad(context):
    expect_status(context, 200)
    expect_value(context, "meta.total", "0")


@when("consulto el saldo del portátil en una sucursal inexistente")
def consulto_el_saldo_del_portatil_en_una_sucursal_inexistente(context):
    store(context, "GET", substitute(context, "inventory/@producto?branch_id=99999"))


@then("se rechaza la referencia a la sucursal")
def se_rechaza_la_referencia_a_la_sucursal(context):
    expect_status(context, 422)
    expect_validation(context, "branch_id")


@then("se rechaza la serie ya vendida")
def se_rechaza_la_serie_ya_vendida(context):
    expect_status(context, 422)


@when("emito el recibo de la venta registrada")
def emito_el_recibo_de_la_venta_registrada(context):
    store(context, "POST", substitute(context, "sales/@venta/receipt"))


@then("el recibo conserva la serie del equipo vendido")
def el_recibo_conserva_la_serie_del_equipo_vendido(context):
    expect_status(context, 201)
    expect_value(context, "data.details.lines.0.serials.0", "\"CLICK-001\"")
    expect_value(context, "data.details.total_cents", "120000")
    expect_value(context, "data.details.lines.0.quantity", "1")


@when("emito un recibo para una venta inexistente")
def emito_un_recibo_para_una_venta_inexistente(context):
    store(context, "POST", substitute(context, "sales/99999/receipt"))


@when("solicito la factura de la venta registrada")
def solicito_la_factura_de_la_venta_registrada(context):
    store(context, "POST", substitute(context, "sales/@venta/invoice"))


@then("la factura queda pendiente y sin CUF")
def la_factura_queda_pendiente_y_sin_cuf(context):
    expect_status(context, 201)
    expect_value(context, "data.status", "\"pending\"")
    expect_value(context, "data.cuf", "null")


@when("solicito la factura de una venta inexistente")
def solicito_la_factura_de_una_venta_inexistente(context):
    store(context, "POST", substitute(context, "sales/99999/invoice"))


@when("consulto el reporte de Sur")
def consulto_el_reporte_de_sur(context):
    store(context, "GET", substitute(context, "reports?branch_id=@sur"))


@then("el reporte muestra una venta y dos unidades recibidas")
def el_reporte_muestra_una_venta_y_dos_unidades_recibidas(context):
    expect_status(context, 200)
    expect_value(context, "data.0.sales", "1")
    expect_value(context, "data.0.units_received", "2")


@when("consulto un reporte cuyo final precede al inicio")
def consulto_un_reporte_cuyo_final_precede_al_inicio(context):
    store(context, "GET", substitute(context, "reports?from=2026-12-09&to=2026-12-01"))


@then("se informa que la fecha final precede al inicio")
def se_informa_que_la_fecha_final_precede_al_inicio(context):
    expect_status(context, 422)
    expect_validation(context, "to")


@given("que se registró una venta del concentrador a nombre de Ana Pérez")
def venta_del_concentrador_a_ana(context):
    store(context, "POST", "sales", {
        "customer_id": context.ids["cliente"],
        "lines": [{"product_id": context.ids["HUB-USB"], "quantity": 1}],
    })
    expect_status(context, 201)
    save_id(context, "venta")

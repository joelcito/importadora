import json
import os
import re
from http.cookiejar import CookieJar
from urllib.error import HTTPError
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


@when('envío {method:w} a "{path}"')
def empty_request(context, method, path):
    store(context, method, substitute(context, path))


@when('envío {method:w} a "{path}" con JSON')
def json_request(context, method, path):
    store(context, method, substitute(context, path), json.loads(substitute(context, context.text)))


@then("la API responde {status:d}")
def expect_status(context, status):
    assert context.status == status, f"Esperado {status}; recibido {context.status}: {context.result}"


@then('"{path}" es {expected}')
def expect_value(context, path, expected):
    value = field(context.result, path)
    assert value == json.loads(substitute(context, expected)), f"{path} contiene {value!r}"


@then('"{path}" está presente')
def expect_present(context, path):
    assert field(context.result, path) is not None


@then('hay un error en "{name}"')
def expect_validation(context, name):
    assert name in context.result["errors"], context.result


@then('guardo el identificador como "{name}"')
def save_id(context, name):
    context.ids[name] = context.result["data"]["id"]


@then('el producto "{sku}" conserva un stock de {quantity:d}')
def expect_inventory(context, sku, quantity):
    status, result = request(context, "GET", f"inventory/{context.ids[sku]}")
    assert status == 200, result
    assert result["product"]["stock"] == quantity, result

@then('guardo "{path}" como "{name}"')
def save_field(context, path, name):
    context.ids[name] = field(context.result, path)

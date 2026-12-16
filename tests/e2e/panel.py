import os
from playwright.sync_api import sync_playwright, expect


def run(backend=None):
    with sync_playwright() as engine:
        browser = engine.chromium.launch(channel=os.getenv("BROWSER_CHANNEL"))
        page = browser.new_page()
        if backend:
            def proxy(route):
                url = route.request.url.replace(os.environ["PANEL_URL"], backend)
                route.fulfill(response=route.fetch(url=url))
            page.route("**/api/v1/**", proxy)
        page.goto(os.getenv("PANEL_URL", "http://127.0.0.1:8080") + "/#/login")
        page.locator('input[type="email"]').fill(os.environ["ADMIN_EMAIL"])
        page.locator('input[type="password"]').fill(os.environ["ADMIN_PASSWORD"])
        with page.expect_response("**/api/v1/login") as login:
            page.locator('button[type="submit"]').click()
        assert login.value.ok
        page.wait_for_url("**/productos")
        expect(page.get_by_text("Productos", exact=True).first).to_be_visible()
        with page.expect_response("**/api/v1/session") as session:
            page.reload()
        assert session.value.ok
        page.wait_for_url("**/productos")
        expect(page.locator('input[type="password"]')).to_have_count(0)
        browser.close()
        print("OK login, productos y sesión restaurada")


if __name__ == "__main__":
    run()

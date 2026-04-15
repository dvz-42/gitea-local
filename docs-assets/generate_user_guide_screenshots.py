#!/usr/bin/env python3
from pathlib import Path
import time

from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.firefox.options import Options
from selenium.webdriver.firefox.service import Service
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait


BASE_URL = "http://gitea.local"
LOGIN_URL = f"{BASE_URL}/gitea/user/login"
PROFILE_URL = f"{BASE_URL}/gitea/guideuser?tab=repositories"
TOKEN_URL = f"{BASE_URL}/gitea/user/settings/applications"
NEW_REPO_URL = f"{BASE_URL}/gitea/repo/create"
REPO_URL = f"{BASE_URL}/gitea/guideuser/guide-notes"
COMMITS_URL = f"{BASE_URL}/gitea/guideuser/guide-notes/commits/branch/main"
SETTINGS_URL = f"{BASE_URL}/gitea/guideuser/guide-notes/settings"

USERNAME = "guideuser"
PASSWORD = "Coursework123!"

OUTPUT_DIR = Path("/home/dvz/gitea-local-coursework/docs-assets/screenshots")
GECKO_PATH = "/snap/bin/geckodriver"


def save_shot(driver: webdriver.Firefox, name: str, width: int, height: int) -> None:
    driver.set_window_size(width, height)
    time.sleep(1.2)
    driver.save_screenshot(str(OUTPUT_DIR / name))


def main() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    options = Options()
    options.add_argument("-headless")
    options.set_preference("network.proxy.type", 0)

    service = Service(GECKO_PATH)
    driver = webdriver.Firefox(service=service, options=options)
    wait = WebDriverWait(driver, 20)

    try:
        driver.get(BASE_URL)
        wait.until(EC.presence_of_element_located((By.TAG_NAME, "body")))
        save_shot(driver, "01-start-page.png", 1440, 980)

        driver.get(LOGIN_URL)
        wait.until(EC.presence_of_element_located((By.ID, "user_name")))
        save_shot(driver, "02-login-page.png", 1440, 980)

        driver.find_element(By.ID, "user_name").send_keys(USERNAME)
        driver.find_element(By.ID, "password").send_keys(PASSWORD)
        driver.find_element(By.CSS_SELECTOR, "button.ui.primary.button").click()
        wait.until(EC.url_contains("/gitea/"))

        driver.get(PROFILE_URL)
        wait.until(EC.presence_of_element_located((By.TAG_NAME, "body")))
        save_shot(driver, "03-user-repositories.png", 1440, 1100)

        driver.get(TOKEN_URL)
        wait.until(EC.presence_of_element_located((By.TAG_NAME, "body")))
        save_shot(driver, "04-access-token-page.png", 1440, 1400)

        driver.get(NEW_REPO_URL)
        wait.until(EC.presence_of_element_located((By.ID, "repo_name")))
        save_shot(driver, "05-create-repository-form.png", 1440, 1280)

        driver.get(REPO_URL)
        wait.until(EC.presence_of_element_located((By.TAG_NAME, "body")))
        save_shot(driver, "06-repository-files.png", 1440, 1100)

        driver.get(COMMITS_URL)
        wait.until(EC.presence_of_element_located((By.TAG_NAME, "body")))
        save_shot(driver, "07-commit-history.png", 1440, 1200)

        driver.get(SETTINGS_URL)
        wait.until(EC.presence_of_element_located((By.TAG_NAME, "body")))
        driver.execute_script("window.scrollTo(0, document.body.scrollHeight);")
        save_shot(driver, "08-delete-repository-section.png", 1440, 1500)
    finally:
        driver.quit()


if __name__ == "__main__":
    main()

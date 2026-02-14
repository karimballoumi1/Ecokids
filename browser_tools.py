import asyncio
from playwright.async_api import async_playwright
from typing import Optional, List, Dict, Any

class BrowserTools:
    def __init__(self):
        self.playwright = None
        self.browser = None
        self.page = None
        self._lock = asyncio.Lock()

    async def start(self):
        """Initialize the browser if not already running."""
        async with self._lock:
            # Check if browser is actually running and connected
            if self.browser:
                try:
                    if not self.browser.is_connected():
                        await self.close()
                except:
                    await self.close()

            if not self.browser:
                self.playwright = await async_playwright().start()
                self.browser = await self.playwright.chromium.launch(
                    headless=False, 
                    args=["--start-maximized"]
                )
                self.page = await self.browser.new_page()
                print("🌐 Browser Started!")

    async def navigate(self, url: str) -> str:
        """Go to a specific URL."""
        url = url.strip().lower()
        
        # 1. Common Shortcuts
        shortcuts = {
            "google": "google.com",
            "youtube": "youtube.com",
            "yt": "youtube.com",
            "facebook": "facebook.com",
            "fb": "facebook.com",
            "instagram": "instagram.com",
            "insta": "instagram.com",
            "twitter": "twitter.com",
            "x": "x.com",
            "gmail": "gmail.com",
            "mail": "gmail.com",
            "amazon": "amazon.com",
            "messenger": "messenger.com",
            "chat": "chatgpt.com",
            "chatgpt": "chatgpt.com",
            "chat gbt": "chatgpt.com",
            "chat gpt": "chatgpt.com",
        }
        
        if url in shortcuts:
            url = shortcuts[url]
        
        # 2. Search Fallback
        if ' ' in url:
            return await self.google_search(url)

        # 3. URL Formatting
        if not url.startswith('http'):
            if '.' not in url:
               url = url + ".com"
            url = 'https://' + url
        
        await self.start()
        try:
            print(f"🌐 Navigating to: {url}")
            await self.page.goto(url, wait_until="domcontentloaded")
            title = await self.page.title()
            return f"Successfully navigated to {url}. Page Title: {title}"
        except Exception as e:
            # If navigation fails, the browser might be dead. detailed restart.
            print(f"⚠️ Navigation failed, restarting browser... Error: {e}")
            await self.close()
            await self.start()
            try:
                await self.page.goto(url, wait_until="domcontentloaded")
                return f"Successfully navigated to {url} (after restart)."
            except Exception as e2:
                 return f"Error navigating to {url}: {str(e2)}"

    async def google_search(self, query: str) -> str:
        """Perform a Google search."""
        await self.start()
        try:
            await self.page.goto(f"https://www.google.com/search?q={query}")
            await self.page.wait_for_selector('div#search')
            
            # Simple extraction of top results
            results = await self.page.evaluate("""() => {
                const items = document.querySelectorAll('div.g');
                return Array.from(items).slice(0, 3).map(item => {
                    const title = item.querySelector('h3')?.innerText || 'No Title';
                    const link = item.querySelector('a')?.href || '#';
                    return `Title: ${title}\nLink: ${link}`;
                });
            }""")
            
            return f"Search Results for '{query}':\n\n" + "\n---\n".join(results)
        except Exception as e:
            return f"Error searching: {str(e)}"

    async def read_page_content(self) -> str:
        """Read the text content of the current page."""
        if not self.page:
            return "Browser not open."
        
        try:
            content = await self.page.inner_text('body')
            # Truncate to avoid context limit overflow
            return content[:2000] + "\n...[Truncated]"
        except Exception as e:
            return f"Error reading page: {str(e)}"
            
    async def click(self, text: str) -> str:
        """Click an element containing the specific text."""
        if not self.page:
            return "Browser not open."
        try:
            # Try specific exact match first, then loose match
            element = self.page.get_by_text(text, exact=True)
            if await element.count() == 0:
                element = self.page.get_by_text(text, exact=False)
            
            if await element.count() > 0:
                await element.first.click()
                return f"Clicked on element containing '{text}'."
            else:
                return f"Could not find element with text '{text}'."
        except Exception as e:
            return f"Error clicking '{text}': {str(e)}"

    async def type_text(self, field_info: str) -> str:
        """Type text. Format: 'Field Name|Text to type' (use pipe separator)"""
        if not self.page:
            return "Browser not open."
        
        if "|" not in field_info:
            return "Error: Input must be 'Field Name|Text to Type'"
            
        field_name, text_to_type = field_info.split("|", 1)
        field_name = field_name.strip()
        text_to_type = text_to_type.strip()
        
        try:
            # Try to find input by placeholder, label, or generic locator
            # 1. By Placeholder
            input_el = self.page.get_by_placeholder(field_name)
            if await input_el.count() == 0:
                # 2. By Label
                input_el = self.page.get_by_label(field_name)
            
            if await input_el.count() > 0:
                await input_el.first.fill(text_to_type)
                return f"Typed '{text_to_type}' into field '{field_name}'."
            else:
                return f"Could not find field matching '{field_name}'."
        except Exception as e:
            return f"Error typing: {str(e)}"

    async def scroll(self, direction: str) -> str:
        """Scroll 'down' or 'up'."""
        if not self.page:
            return "Browser not open."
        try:
            if "down" in direction.lower():
                await self.page.evaluate("window.scrollBy(0, 500)")
                return "Scrolled Down"
            else:
                await self.page.evaluate("window.scrollBy(0, -500)")
                return "Scrolled Up"
        except Exception as e:
            return f"Error scrolling: {str(e)}"

    async def get_interactive_elements(self) -> str:
        """Get a list of clickable text/buttons to help the agent."""
        if not self.page: return ""
        try:
            # Simple script to find buttons and links
            elements = await self.page.evaluate("""() => {
                const els = Array.from(document.querySelectorAll('button, a, input[type="submit"], [role="button"]'));
                return els.map(e => e.innerText || e.getAttribute('aria-label') || e.value || '').filter(t => t.length > 0 && t.length < 30).slice(0, 50);
            }""")
            return "Visible clickable items:\n- " + "\n- ".join(set(elements))
        except:
            return ""

    async def type_in_focused(self, text: str) -> str:
        """Type text into the currently focused element."""
        if not self.page:
            return "Browser not open."
        try:
            await self.page.keyboard.type(text)
            return f"Typed '{text}' into focused field."
        except Exception as e:
            return f"Error typing: {str(e)}"

    async def go_back(self) -> str:
        """Go back to the previous page."""
        if not self.page:
            return "Browser not open."
        try:
            await self.page.go_back()
            title = await self.page.title()
            return f"Went back. Now on: {title}"
        except Exception as e:
            return f"Error going back: {str(e)}"

    async def refresh(self) -> str:
        """Refresh the current page."""
        if not self.page:
            return "Browser not open."
        try:
            await self.page.reload()
            title = await self.page.title()
            return f"Refreshed. Page: {title}"
        except Exception as e:
            return f"Error refreshing: {str(e)}"

    async def close(self):
        """Close the browser."""
        if self.browser:
            await self.browser.close()
            self.browser = None
        if self.playwright:
            await self.playwright.stop()
            self.playwright = None

# Global instance
browser_tools = BrowserTools()

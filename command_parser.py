"""
Professional Voice-to-Browser Command Interpreter v2.0
=======================================================
Handles COMPOUND commands like:
"Open YouTube and search for Balti music"
"Go to Amazon and search iPhone 15"

Architecture:
1. Voice Input -> Compound Command Splitter
2. Each sub-command -> Pattern Parser
3. Sequential Execution with site-aware context
"""
import re
import asyncio
from typing import Optional, Tuple, List
from dataclasses import dataclass
from enum import Enum

class ActionType(Enum):
    OPEN = "open"
    SEARCH = "search"
    CLICK = "click"
    TYPE = "type"
    SCROLL = "scroll"
    READ = "read"
    BACK = "back"
    REFRESH = "refresh"
    PLAY = "play"
    UNKNOWN = "unknown"

@dataclass
class ParsedCommand:
    action: ActionType
    target: str
    confidence: float

class CommandParser:
    """
    Parses natural language voice commands into structured actions.
    Supports compound commands with 'and', 'then', 'puis', etc.
    """
    
    # Compound command separators
    SEPARATORS = [
        r'\s+and\s+',
        r'\s+then\s+', 
        r'\s+et\s+',
        r'\s+puis\s+',
        r'\s+ensuite\s+',
        r',\s*',
    ]
    
    # Keyword patterns for each action type
    PATTERNS = {
        ActionType.OPEN: [
            r"^(?:open|ouvrir|ouvre|go to|aller à|افتح|فتح|navigate)\s+(.+?)(?:\s+and|\s+et|\s+puis|$)",
            r"^(.+?\.(?:com|org|net|fr|io))$",  # Direct URL
        ],
        ActionType.SEARCH: [
            r"(?:search|recherche|cherche|ابحث|بحث|find|trouver|saisir|tape|type)\s+(?:for\s+)?(?:une?\s+)?(?:musique\s+(?:de\s+)?)?(.+)",
            r"(?:look for|looking for)\s+(.+)",
        ],
        ActionType.CLICK: [
            r"(?:click|cliquer|clique|tap|appuie|اضغط|press|select|choisir)\s+(?:on\s+)?(?:the\s+)?(?:first\s+)?(.+)",
        ],
        ActionType.PLAY: [
            r"(?:play|jouer|joue|lancer|lance|écouter|écoute)\s*(?:the\s+)?(?:first\s+)?(?:video|vidéo|music|musique)?",
        ],
        ActionType.SCROLL: [
            r"(?:scroll|défiler)\s+(up|down|haut|bas)",
        ],
        ActionType.READ: [
            r"(?:read|lire|lis)\s+(?:the\s+)?(?:page|content)?",
        ],
        ActionType.BACK: [
            r"(?:go back|retour|revenir|back)$",
        ],
        ActionType.REFRESH: [
            r"(?:refresh|reload|actualiser)$",
        ],
    }
    
    # Site shortcuts
    SITE_SHORTCUTS = {
        "youtube": "youtube.com", "yt": "youtube.com",
        "google": "google.com",
        "facebook": "facebook.com", "fb": "facebook.com",
        "instagram": "instagram.com", "insta": "instagram.com",
        "twitter": "twitter.com", "x": "x.com",
        "amazon": "amazon.com",
        "wikipedia": "wikipedia.org", "wiki": "wikipedia.org",
        "gmail": "gmail.com", "mail": "gmail.com",
        "github": "github.com",
        "spotify": "spotify.com",
        "netflix": "netflix.com",
        "chatgpt": "chat.openai.com",
    }
    
    def split_compound(self, text: str) -> List[str]:
        """Split a compound command into individual parts."""
        text = text.strip()
        
        # Try each separator
        for sep in self.SEPARATORS:
            parts = re.split(sep, text, flags=re.IGNORECASE)
            if len(parts) > 1:
                return [p.strip() for p in parts if p.strip()]
        
        return [text]  # Single command
    
    def parse(self, text: str) -> ParsedCommand:
        """Parse a single voice command into a structured action."""
        text = text.lower().strip()
        
        # Remove common filler words
        text = re.sub(r'^(please|s\'il te plaît|svp)\s+', '', text)
        
        # Try each action type
        for action_type, patterns in self.PATTERNS.items():
            for pattern in patterns:
                match = re.search(pattern, text, re.IGNORECASE)
                if match:
                    target = match.group(1) if match.groups() else ""
                    target = self._normalize_target(action_type, target)
                    return ParsedCommand(
                        action=action_type,
                        target=target,
                        confidence=0.9
                    )
        
        # Check if it's just a site name
        if text in self.SITE_SHORTCUTS:
            return ParsedCommand(
                action=ActionType.OPEN,
                target=self.SITE_SHORTCUTS[text],
                confidence=0.8
            )
        
        return ParsedCommand(
            action=ActionType.UNKNOWN,
            target=text,
            confidence=0.0
        )
    
    def _normalize_target(self, action: ActionType, target: str) -> str:
        """Clean and normalize the target."""
        target = target.strip()
        
        # Remove trailing punctuation
        target = re.sub(r'[.!?]+$', '', target)
        
        if action == ActionType.OPEN:
            if target in self.SITE_SHORTCUTS:
                return self.SITE_SHORTCUTS[target]
            if target and "." not in target and " " not in target:
                return f"{target}.com"
        
        elif action == ActionType.SCROLL:
            return "down" if target in ["bas", "down", ""] else "up"
        
        return target


class BrowserController:
    """
    High-level browser controller with site-aware search.
    """
    
    def __init__(self, browser_tools):
        self.parser = CommandParser()
        self.tools = browser_tools
        self.current_site = None  # Track current site for context
        
    async def execute_voice_command(self, voice_text: str) -> str:
        """
        Main entry point. Handles compound commands.
        """
        # Split into sub-commands
        sub_commands = self.parser.split_compound(voice_text)
        print(f"📝 Split into {len(sub_commands)} command(s): {sub_commands}")
        
        results = []
        
        for cmd_text in sub_commands:
            cmd = self.parser.parse(cmd_text)
            print(f"🎯 Parsed: {cmd.action.value} -> '{cmd.target}'")
            
            if cmd.action == ActionType.UNKNOWN:
                # Try to infer based on context
                if self.current_site:
                    # If we're on a site, treat unknown as search
                    cmd = ParsedCommand(ActionType.SEARCH, cmd.target, 0.7)
                else:
                    results.append(f"❓ Unknown: {cmd_text}")
                    continue
            
            try:
                result = await self._execute_action(cmd)
                results.append(result)
                
                # Small delay between actions for page loading
                await asyncio.sleep(0.5)
                
            except Exception as e:
                results.append(f"❌ Error: {str(e)}")
        
        return " | ".join(results) if results else "No actions executed."
    
    async def _execute_action(self, cmd: ParsedCommand) -> str:
        """Execute a parsed command with site awareness."""
        
        if cmd.action == ActionType.OPEN:
            result = await self.tools.navigate(cmd.target)
            # Track current site
            if "youtube" in cmd.target:
                self.current_site = "youtube"
            elif "google" in cmd.target:
                self.current_site = "google"
            elif "amazon" in cmd.target:
                self.current_site = "amazon"
            else:
                self.current_site = cmd.target
            return result
        
        elif cmd.action == ActionType.SEARCH:
            # Site-aware search
            if self.current_site == "youtube":
                return await self._youtube_search(cmd.target)
            elif self.current_site == "amazon":
                return await self._amazon_search(cmd.target)
            else:
                return await self.tools.google_search(cmd.target)
        
        elif cmd.action == ActionType.CLICK:
            return await self.tools.click(cmd.target)
        
        elif cmd.action == ActionType.PLAY:
            # Site-specific play
            if self.current_site == "youtube":
                return await self._youtube_play_first()
            return await self.tools.click("play")
        
        elif cmd.action == ActionType.TYPE:
            return await self.tools.type_in_focused(cmd.target)
        
        elif cmd.action == ActionType.SCROLL:
            return await self.tools.scroll(cmd.target)
        
        elif cmd.action == ActionType.READ:
            return await self.tools.read_page_content()
        
        elif cmd.action == ActionType.BACK:
            return await self.tools.go_back()
        
        elif cmd.action == ActionType.REFRESH:
            return await self.tools.refresh()
        
        return "Unknown action"
    
    async def _youtube_search(self, query: str) -> str:
        """Search on YouTube by typing in the search box."""
        try:
            # Click on search box
            await self.tools.page.click('input#search, [name="search_query"]')
            await asyncio.sleep(0.3)
            
            # Type the query
            await self.tools.page.fill('input#search, [name="search_query"]', query)
            await asyncio.sleep(0.2)
            
            # Press Enter to search
            await self.tools.page.keyboard.press('Enter')
            await asyncio.sleep(1.5)  # Wait for results
            
            return f"Searched YouTube for '{query}'"
        except Exception as e:
            return f"YouTube search error: {str(e)}"
    
    async def _youtube_play_first(self) -> str:
        """Click on the first YouTube video result."""
        try:
            # Wait for video results
            await self.tools.page.wait_for_selector('ytd-video-renderer, ytd-rich-item-renderer', timeout=5000)
            
            # Click first video
            await self.tools.page.click('ytd-video-renderer a#video-title, ytd-rich-item-renderer a#video-title-link')
            await asyncio.sleep(1)
            
            return "Playing first video!"
        except Exception as e:
            return f"Error playing video: {str(e)}"
    
    async def _amazon_search(self, query: str) -> str:
        """Search on Amazon."""
        try:
            await self.tools.page.fill('#twotabsearchtextbox', query)
            await self.tools.page.click('#nav-search-submit-button')
            await asyncio.sleep(1)
            return f"Searched Amazon for '{query}'"
        except Exception as e:
            return f"Amazon search error: {str(e)}"


# Singleton
_controller = None

def get_controller(browser_tools):
    global _controller
    if _controller is None:
        _controller = BrowserController(browser_tools)
    return _controller

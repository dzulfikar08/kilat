/// iOS gives no list of installed apps, so this is the list Kilat knows. iOS 27.3 answers
/// `detect` for 25 apps at most; the others show until opening one fails.
enum Catalog {
    private static func a(_ name: String, _ url: String, _ aliases: String...) -> Target {
        Target(id: url, name: name, aliases: aliases, url: url)
    }
    private static func d(_ name: String, _ url: String, _ aliases: String...) -> Target {
        Target(id: url, name: name, aliases: aliases, url: url, detect: true)
    }

    static let all: [Target] = [
        d("WhatsApp", "whatsapp://", "wa"), d("Instagram", "instagram://app", "ig"), d("YouTube", "youtube://", "yt"),
        a("Messages", "messages://", "sms", "imessage"), a("Phone", "mobilephone://", "call", "telepon"),
        a("Camera", "camera://", "kamera"), a("Photos", "photos-redirect://", "foto"), a("Safari", "x-web-search://", "browser"),
        a("Settings", "app-prefs:", "pengaturan"), a("Mail", "message://", "email"), a("Calendar", "calshow://", "kalender"),
        a("Notes", "mobilenotes://", "catatan"), a("Maps", "maps://", "peta"), a("Clock", "clock-alarm://", "alarm", "timer", "jam"),
        d("Threads", "barcelona://"), d("Telegram", "tg://"), d("Facebook", "fb://"), a("Messenger", "fb-messenger://"),
        d("X", "twitter://", "twitter"), d("TikTok", "snssdk1233://"), d("Spotify", "spotify://"), d("LinkedIn", "linkedin://"),
        d("Gmail", "googlegmail://"), d("Google Maps", "comgooglemaps://", "gmaps"), d("Chrome", "googlechrome://"),
        a("Google Drive", "googledrive://", "drive"), a("Google Photos", "googlephotos://"),
        a("Google Calendar", "googlecalendar://", "gcal"), a("Google Meet", "gmeet://", "meet"),
        a("Google Translate", "googletranslate://", "terjemahan"), d("Slack", "slack://open"), d("Discord", "discord://"),
        d("Notion", "notion://"), d("GitHub", "github://"), d("ChatGPT", "chatgpt://", "openai"), d("Claude", "claude://"),
        d("Netflix", "nflx://"), a("Zoom", "zoomus://"), a("Teams", "msteams://", "microsoft teams"),
        a("Outlook", "ms-outlook://"), a("Reddit", "reddit://"), a("Pinterest", "pinterest://"), d("Grab", "grab://open"),
        d("Gojek", "gojek://", "gopay"), d("Tokopedia", "tokopedia://", "tokped"), d("Shopee", "shopeeid://"),
        d("Traveloka", "traveloka://"), a("Waze", "waze://"), a("Uber", "uber://"), a("Canva", "canva://"),
        a("CapCut", "capcut://"), a("Figma", "figma://"), a("Linear", "linear://"), a("Firefox", "firefox://"),
        a("Signal", "sgnl://"), a("LINE", "line://"), a("Snapchat", "snapchat://"), a("Strava", "strava://"),
        a("Duolingo", "duolingo://"), a("Airbnb", "airbnb://"),
        a("App Store", "itms-apps://apps.apple.com"), a("Reminders", "x-apple-reminderkit://", "pengingat"),
        a("Files", "shareddocuments://", "berkas"), a("FaceTime", "facetime://"),
        a("Music", "music://", "musik"), a("Podcasts", "podcasts://"), a("Books", "ibooks://", "buku"),
        a("Health", "x-apple-health://", "kesehatan"), a("Fitness", "fitnessapp://"), a("Wallet", "shoebox://", "dompet"),
        a("Weather", "weather://", "cuaca"), a("Stocks", "stocks://", "saham"), a("Shortcuts", "shortcuts://", "pintasan"),
        a("Calculator", "calc://", "kalkulator"), a("Voice Memos", "voicememos://", "rekam"), a("Find My", "findmy://"),
        a("TV", "videos://"), a("TestFlight", "itms-beta://"),
    ]
}

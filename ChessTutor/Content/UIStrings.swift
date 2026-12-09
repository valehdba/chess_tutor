import Foundation

/// Azerbaijani translations for interface strings. The English text is the key.
enum UIStrings {
    static let base: [String: String] = [
        // Tabs & titles
        "Learn": "Öyrən", "Openings": "Debütlər", "Puzzles": "Tapmacalar", "Play": "Oyun", "Settings": "Ayarlar",
        "Learn Chess": "Şahmat öyrən", "Play & Learn": "Oyna və öyrən",
        "Your progress": "Sizin irəliləyişiniz", "lessons done": "tamamlanmış dərs", "puzzles solved": "həll edilmiş tapmaca",

        // Common buttons
        "Back": "Geri", "Next": "Növbəti", "Hint": "Məsləhət", "Finish": "Bitir", "Restart": "Yenidən",
        "Quit": "Çıx", "Start": "Başla", "Undo": "Geri al", "Resign": "Təslim ol", "Rematch": "Təkrar oyun",
        "Show move": "Gedişi göstər", "Watch": "İzlə", "Practice": "Məşq", "Mode": "Rejim", "Promote to": "Çevir:",

        // Openings
        "Playing White": "Ağ ilə oyun", "Playing Black": "Qara ilə oyun",
        "Play the White moves": "Ağın gedişlərini oynayın", "Play the Black moves": "Qaranın gedişlərini oynayın",
        "Starting position": "Başlanğıc mövqe",
        "You are %@.": "Siz %@ ilə oynayırsınız.",
        "Make the first move.": "İlk gedişi edin.",
        "White will start; reply with the book move.": "Ağ başlayacaq; kitab gedişi ilə cavab verin.",
        "Line complete!": "Variant tamamlandı!",
        "Not the book move here. The main line is %@: %@": "Burada kitab gedişi bu deyil. Əsas variant: %@. %@",
        "Beginner": "Başlanğıc", "Intermediate": "Orta",

        // Puzzles
        "All puzzles": "Bütün tapmacalar", "Next puzzle": "Növbəti tapmaca", "Solved!": "Həll olundu!",
        "Good — keep going.": "Yaxşı — davam edin.",
        "That's not it. Take another look — or use the hint.": "Bu deyil. Yenidən baxın — və ya məsləhətdən istifadə edin.",
        "%@ to play — checkmate in %d": "%@ gedişi — %d gedişdə mat",
        "%@ to play — win material": "%@ gedişi — material qazanın",
        "Puzzle Rush": "Sürət rejimi",
        "3-minute sprint: solve as many as you can. 3 mistakes and it's over.": "3 dəqiqəlik yarış: bacardığınız qədər tapmaca həll edin. 3 səhvdən sonra oyun bitir.",
        "Best: %d": "Rekord: %d", "Score: %d": "Xal: %d", "Time's up!": "Vaxt bitdi!", "Game over": "Oyun bitdi",
        "New record!": "Yeni rekord!", "Play again": "Yenidən oyna",

        // Play setup
        "You play": "Siz oynayırsınız", "Colour": "Rəng", "White": "Ağ", "Black": "Qara",
        "Opponent": "Rəqib", "Level": "Səviyyə",
        "Club player": "Həvəskar", "Strong": "Güclü",
        "Makes frequent mistakes. Great for practising your opening.": "Tez-tez səhv edir. Debütü məşq etmək üçün əladır.",
        "Plays solid chess but misses deeper tactics.": "Möhkəm oynayır, amma dərin taktikaları görmür.",
        "Sees tactics three plies deep. Be careful!": "Taktikanı üç yarımgediş dərinlikdə görür. Ehtiyatlı olun!",
        "Time control": "Vaxt nəzarəti", "Unlimited": "Limitsiz",
        "Minutes + increment per move (seconds)": "Dəqiqə + hər gedişə əlavə vaxt (saniyə)",
        "A coach comments on every move you make: opening principles, tactics, and mistakes.": "Məşqçi hər gedişinizi şərh edir: debüt prinsipləri, taktika və səhvlər.",
        "Start game": "Oyuna başla",

        // Game
        "Engine": "Kompüter", "You": "Siz", "Coach": "Məşqçi",
        "Make a move. Remember: control the centre, develop your knights and bishops, castle early.": "Gediş edin. Yadda saxlayın: mərkəzə nəzarət edin, at və filləri inkişaf etdirin, tez rokirovka edin.",
        "Your move": "Sizin gedişiniz", "check!": "şah!", "Opponent is thinking…": "Rəqib düşünür…",
        "Resign this game?": "Oyundan təslim olmaq istəyirsiniz?",
        "You resigned": "Təslim oldunuz", "You ran out of time": "Vaxtınız bitdi", "Opponent ran out of time": "Rəqibin vaxtı bitdi",
        "Checkmate — you lost": "Mat — uduzdunuz", "Checkmate — you won! 🎉": "Mat — qalib gəldiniz! 🎉",
        "Draw by stalemate": "Pat — heç-heçə", "Draw — insufficient material": "Heç-heçə — material çatışmır",
        "Draw — 50-move rule": "Heç-heçə — 50 gediş qaydası",

        // Coach
        "Excellent": "Əla", "Good": "Yaxşı", "Inaccuracy": "Qeyri-dəqiqlik", "Mistake": "Səhv", "Blunder": "Kobud səhv",
        "Checkmate!": "Mat!",
        "You delivered mate with %@. Well played.": "%@ ilə mat etdiniz. Əla oyun.",
        "It allows %@ — checkmate.": "Bu, %@ gedişinə imkan verir — mat.",
        "Your %1$@ can be taken by the opponent's %2$@ (%3$@), and you don't get enough in return.": "Sizin %1$@ fiquru rəqibin %2$@ fiquru ilə (%3$@) vurula bilər və əvəzində kifayət qədər qazanmırsınız.",
        "The reply %@ gives your opponent a clear advantage.": "%@ cavabı rəqibinizə aydın üstünlük verir.",
        "%@ was stronger.": "%@ daha güclü idi.",
        "Solid. This is one of the best moves in the position.": "Möhkəm. Bu, mövqedəki ən yaxşı gedişlərdən biridir.",
        "A reasonable move.": "Məntiqli gediş.",
        "(Not a blunder, but keep it in mind.)": "(Kobud səhv deyil, amma yadda saxlayın.)",
        "Check! Always ask whether a forcing move leads somewhere before you play it.": "Şah! Məcburi gediş oynamazdan əvvəl onun bir yerə aparıb-aparmadığını yoxlayın.",
        "Good capture. You won material safely.": "Yaxşı vurma. Materialı təhlükəsiz qazandınız.",
        "The engine slightly prefers %@.": "Kompüter bir qədər %@ gedişinə üstünlük verir.",
        "Castling: your king is safer and your rook joins the game. Textbook.": "Rokirovka: şahınız daha təhlükəsizdir, qalanız oyuna qoşulur. Dərslik gedişi.",
        "Bringing the queen out early lets your opponent attack it with tempo. Develop knights and bishops first.": "Vəziri tez çıxarmaq rəqibə ona tempo ilə hücum etməyə imkan verir. Əvvəlcə at və filləri inkişaf etdirin.",
        "Edge-pawn moves rarely help in the opening. Fight for the centre and develop pieces instead.": "Debütdə kənar piyada gedişləri nadir hallarda kömək edir. Əvəzində mərkəz uğrunda mübarizə aparın və fiqurları inkişaf etdirin.",
        "Developing a minor piece — exactly what the opening is for. Next: control the centre and castle.": "Yüngül fiqurun inkişafı — debütün məqsədi məhz budur. Növbəti: mərkəzə nəzarət və rokirovka.",
        "You are moving a piece for the second time while other pieces are still at home. Develop everything first.": "Digər fiqurlar hələ yerindəykən fiquru ikinci dəfə oynayırsınız. Əvvəlcə hamısını inkişaf etdirin.",
        "A central pawn. Controlling d4/e4/d5/e5 gives your pieces space and open lines.": "Mərkəz piyadası. d4/e4/d5/e5-ə nəzarət fiqurlarınıza yer və açıq xətlər verir.",
        "piece": "fiqur",
        "pawn": "piyada", "knight": "at", "bishop": "fil", "rook": "qala", "queen": "vəzir", "king": "şah",

        // Settings
        "Language": "Dil", "Board theme": "Lövhə rəngi", "Classic": "Klassik", "Green": "Yaşıl", "Blue": "Mavi",
        "Show coach comments": "Məşqçi şərhlərini göstər", "Reset progress": "İrəliləyişi sıfırla",
        "Erase all lessons, puzzles and openings progress?": "Bütün dərs, tapmaca və debüt irəliləyişi silinsin?",
        "Chess Tutor teaches openings, tactics, checkmates and endgames. Play against the engine and train tactics with Puzzle Rush.": "Chess Tutor debütləri, taktikanı, matları və endşpili öyrədir. Kompüterlə oynayın və Sürət rejimi ilə taktika məşq edin."
    ]
}

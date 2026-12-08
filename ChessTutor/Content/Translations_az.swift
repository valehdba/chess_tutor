import Foundation

// Azerbaijani translations of the course content. Tables are keyed by content id and
// must mirror the structure of the English content (checked by Tools/SelfTest).

struct AZStep {
    let title: String
    let text: String
    var hint: String? = nil
    var ok: String? = nil
    var wrong: String? = nil
}

struct AZLesson {
    let title: String
    let subtitle: String
    let steps: [AZStep]
}

struct AZOpening {
    let name: String
    let summary: String
    let ideas: [String]
    let notes: [String]
}

struct AZPuzzle {
    let title: String
    let theme: String
    let hint: String
    let explanation: String
}

private func st(_ t: String, _ x: String) -> AZStep { AZStep(title: t, text: x) }
private func tk(_ t: String, _ x: String, _ hint: String, _ ok: String, wrong: String? = nil) -> AZStep {
    AZStep(title: t, text: x, hint: hint, ok: ok, wrong: wrong)
}

enum Localizer {
    static let defaultWrongAZ = "Düz deyil — məsləhətə baxın və yenidən cəhd edin."

    static func course(_ c: Course) -> Course {
        let meta = AZContent.courses[c.id]
        return Course(id: c.id, title: meta?.0 ?? c.title, blurb: meta?.1 ?? c.blurb,
                      icon: c.icon, colorName: c.colorName, lessons: c.lessons.map(lesson))
    }

    static func lesson(_ l: Lesson) -> Lesson {
        guard let az = AZContent.lessons[l.id], az.steps.count == l.steps.count else { return l }
        let steps = zip(l.steps, az.steps).map { (s, t) -> LessonStep in
            let task = s.task.map { old -> LessonTask in
                let wrong = t.wrong ?? (old.wrong == LessonTask.defaultWrong ? defaultWrongAZ : old.wrong)
                return LessonTask(old.accepted, hint: t.hint ?? old.hint, success: t.ok ?? old.success, wrong: wrong)
            }
            return LessonStep(t.title, t.text, fen: s.fen, highlights: s.highlights, arrows: s.arrows, task: task, flip: s.flip)
        }
        return Lesson(id: l.id, title: az.title, subtitle: az.subtitle, steps: steps)
    }

    static func opening(_ o: Opening) -> Opening {
        guard let az = AZContent.openings[o.id], az.notes.count == o.moves.count else { return o }
        let moves = zip(o.moves, az.notes).map { OpeningMove(uci: $0.uci, note: $1) }
        return Opening(id: o.id, name: az.name, side: o.side, level: o.level, summary: az.summary, ideas: az.ideas, moves: moves)
    }

    static func puzzle(_ p: Puzzle) -> Puzzle {
        guard let az = AZContent.puzzles[p.id] else { return p }
        return Puzzle(id: p.id, title: az.title, theme: az.theme, fen: p.fen, mateIn: p.mateIn,
                      solution: p.solution, hint: az.hint, explanation: az.explanation)
    }
}

enum AZContent {
    static let courses: [String: (String, String)] = [
        "basics": ("Şahmat əsasları", "Fiqurların gedişi, xüsusi qaydalar, şah və mat."),
        "opening": ("Debüt prinsipləri", "Hər oyuna düzgün başlamaq — vacib olan 6 qayda."),
        "tactics": ("Taktika", "Çəngəl, bağlama, şiş və açılmış hücum — maddi üstünlük qazandıran fəndlər."),
        "mates": ("Mat modelləri", "Oyunu bitirmək: bilməli olduğunuz matlar."),
        "endgames": ("Endşpil", "Qazanılmış mövqeləri reallaşdırın və bərabərliyi qoruyun."),
        "strategy": ("Necə qalib gəlmək", "Planlar, piyada strukturu və hər gediş üçün düşünmə qaydası.")
    ]

    static let lessons: [String: AZLesson] = [
        // MARK: Basics
        "b-pieces": AZLesson(title: "Fiqurlar necə gedir", subtitle: "Hər fiquru sınayın", steps: [
            tk("Qala", "Qala düz xətt boyunca istənilən sayda xana gedir: irəli, geri və ya yana. Onu lövhənin yuxarısına aparın.",
               "a1-dəki qalaya, sonra a8-ə toxunun.", "Qalalar açıq xətləri çox sevir."),
            tk("Fil", "Fil çəpinə istənilən sayda xana gedir, ona görə həmişə eyni rəngli xanalarda qalır. Onu h6-ya aparın.",
               "c1-dən h6-ya qədər çəpinə gedin.", "Filler uzun, açıq diaqonallarda ən güclüdür."),
            tk("At", "At L şəklində tullanır (bir istiqamətdə iki xana, yana bir xana) və başqa fiqurların üstündən tullana bilər. Onu c3-ə aparın.",
               "b1-dən at a3, c3 və ya d2-yə gedə bilər.", "Atlar mərkəzə yaxın daha güclüdür."),
            tk("Vəzir", "Vəzir qalanın və filin imkanlarını birləşdirir: istənilən məsafədə düz və ya çəp xətt boyunca gedir. Onu h5-ə aparın.",
               "d1-dən h5-ə çəpinə gedin.", "Ən güclü fiqurdur — amma onu tez çıxarmayın!"),
            tk("Şah", "Şah istənilən istiqamətdə bir xana gedir. O, heç vaxt şaha məruz xanaya gedə bilməz. Onu bir xana aparın.",
               "İstənilən qonşu xana uyğundur.", "Şahınız hər qiymətə qorumalı olduğunuz fiqurdur."),
            tk("Piyada", "Piyada irəli bir xana, başlanğıc cərgəsindən isə iki xana gedir və çəpinə vurur. Bu piyadanı irəli sürün.",
               "Düz irəli bir və ya iki xana.", "Piyadalar şahmatın canıdır — geri qayıda bilmirlər.")
        ]),
        "b-special": AZLesson(title: "Xüsusi gedişlər", subtitle: "Rokirovka, gedərkən vurma, çevrilmə", steps: [
            tk("Rokirovka", "Oyun boyu bir dəfə şahı qalaya doğru iki xana aparın, qala isə onun üstündən tullanıb o biri tərəfə keçir. Şah və ya qala artıq gediş edibsə, şah altındadırsa və ya şah hücum altındakı xanadan keçirsə rokirovka olmaz. İndi rokirovka edin.",
               "Şahı e1-dən g1-ə aparın.", "Kiçik rokirovka — şah təhlükəsiz, qala fəaldır."),
            tk("Gedərkən vurma (en passant)", "Rəqib piyadası iki xana gedib sizin piyadanızın yanında dayanırsa, onu sanki bir xana gedibmiş kimi vura bilərsiniz — amma yalnız dərhal növbəti gedişdə. Qara indicə ...d5 oynadı. Gedərkən vurun!",
               "d6 xanasına çəpinə vurun.", "Dəqiq. Siz d6-ya düşsəniz də d5 piyadası lövhədən çıxır."),
            tk("Piyadanın çevrilməsi", "Son cərgəyə çatan piyada vəzir, qala, fil və ya at olmalıdır — demək olar ki, həmişə vəzir. Çevirin!",
               "Piyadanı e8-ə aparın və fiqur seçin.", "Yeni vəzir! Buna görə hər piyada vacibdir.")
        ]),
        "b-mate": AZLesson(title: "Şah, mat və pat", subtitle: "Oyun necə bitir", steps: [
            st("Şah və mat", "Şah hücum altında olanda ona şah deyilir və siz şahı çəkməli, hücumu bağlamalı və ya hücum edən fiquru vurmalısınız. Qanuni çıxış yolu yoxdursa, bu matdır və oyun bitir. Əgər gediş növbəsi olan tərəfin şahı yoxdur, amma qanuni gedişi də yoxdursa, bu patdır — heç-heçə. Burada qara pata düşüb: şah yoxdur, gediş yoxdur."),
            tk("Axmaq mat", "Mümkün olan ən sürətli mat. Ağ f3 və g4 ilə şahın önünü zəiflədib. Siz qarasınız — mat edin!",
               "Vəzir d8-dən h4-ə çəpinə gedə bilər.", "Qh4#! Dərs: erkən piyada gedişləri ilə şahın diaqonalını açmayın.")
        ]),
        "b-notation": AZLesson(title: "Şahmat qeydini oxumaq", subtitle: "Nf3, exd5, O-O, #", steps: [
            st("Xanalar və fiqurlar", "Şaquli xətlər a–h (soldan sağa), üfüqi xətlər 1–8 (ağın tərəfindən aşağıdan yuxarı). Gediş fiqur hərfi (K — şah, Q — vəzir, R — qala, B — fil, N — at; piyadanın hərfi yoxdur) və hədəf xanadan ibarətdir: Nf3 — at f3-ə gedir. 'x' vurma, '+' şah, '#' mat deməkdir; O-O kiçik, O-O-O böyük rokirovka, =Q isə çevrilmədir. Bu tətbiqdə beynəlxalq ingilis hərfləri işlədilir."),
            st("Fiqurların qiyməti", "Piyada = 1, at = 3, fil = 3, qala = 5, vəzir = 9. Şahın qiyməti yoxdur, çünki onu itirmək oyunu bitirir. Hər vurma və ya dəyişmədən əvvəl bu rəqəmlərdən istifadə edin: aldığınızdan az verin.")
        ]),

        // MARK: Opening principles
        "op-centre": AZLesson(title: "1. Mərkəz uğrunda mübarizə", subtitle: "d4, e4, d5, e5", steps: [
            st("Mərkəz güc deməkdir", "Dörd mərkəz xanası (d4, e4, d5, e5) lövhədəki ən vacib xanalardır. Mərkəzdəki fiqur lövhənin ortasında 8-ə qədər xanaya hücum edir; kənardakı eyni fiqur isə yalnız bir neçəsinə. Orada olan piyadalar da rəqibin yerini daraldır."),
            tk("Növbə sizdədir: mərkəzi tutun", "Mərkəz piyadasını iki xana irəli sürün. 1.e4 və 1.d4 şahmatda ən populyar ilk gedişlərdir.",
               "Şahın (e2) və ya vəzirin (d2) qarşısındakı piyadaya, sonra iki xana irəli toxunun.",
               "Əla başlanğıc! Bu piyada vəzir və filiniz üçün xətlər açır və mərkəz uğrunda mübarizə aparır."),
            st("Bu niyə işləyir", "1.e4 e5-dən sonra hər iki tərəfin mərkəzdə piyadası var. İndi fiqurlarınızın yeri var: f1 fili və d1 vəziri açıq diaqonallara malikdir, atlar isə f3/c3-ə tullana bilər.")
        ]),
        "op-develop": AZLesson(title: "2. Əvvəlcə atları, sonra filləri inkişaf etdirin", subtitle: "Bütün fiqurları oyuna gətirin", steps: [
            st("Fiqurlar oyunda olmalıdır", "Başlanğıc xanasındakı fiqur heç nə etmir. Atlarınızı və filləri erkən inkişaf etdirin — əvvəlcə atları, çünki onların yeri adətən aydındır (f3/c3). Debütdə hər fiquru yalnız bir dəfə oynamağa çalışın."),
            tk("Təhdidlə inkişaf", "Atı elə inkişaf etdirin ki, o eyni zamanda nəyəsə hücum etsin. Qaranın e5 piyadası hazırda müdafiəsizdir!",
               "Nf3 (g1 → f3) e5 piyadasına hücum edir.", "Nf3! Fiqur çıxarır, mərkəzə nəzarət edir və e5-ə hücum edir — bir gedişdə üç iş."),
            tk("İndi fil", "Qara ...Nc6 ilə müdafiə etdi. Filinizi rəqibin mövqeyinə baxan xanaya çıxarın. Filləri uzun diaqonallar sevir.",
               "Bc4 (İtalyan oyunu) və ya Bb5 (Rui Lopes) klassik seçimlərdir.", "Əla. Hər iki xana qaranın şah cinahına/atına baxır. Növbəti: rokirovka!")
        ]),
        "op-castle": AZLesson(title: "3. Tez rokirovka edin", subtitle: "Təhlükəsiz şah, fəal qala", steps: [
            st("Rokirovka nə üçün?", "Rokirovka bir gedişdə iki iş görür: şahınızı piyadaların arxasına gizlədir və qalanı mərkəzə yaxınlaşdırır. Qayda: ilk 10 gedişdə rokirovka edin. Şah və ya həmin qala gediş edibsə, şah altındasınızsa və ya şah hücum altındakı xanadan keçirsə rokirovka etmək olmaz."),
            tk("Növbə sizdədir: kiçik rokirovka", "Şahla qala arasındakı xanalar boşdur. Şahı qalaya doğru iki xana aparın.",
               "e1-dəki şaha, sonra g1-ə toxunun.", "Rokirovka! Şah təhlükəsiz, f1-dəki qala isə hərəkətə hazırdır.")
        ]),
        "op-queen": AZLesson(title: "4. Vəziri tez çıxarmayın", subtitle: "Onu cəzalandırmağı öyrənin", steps: [
            st("Erkən vəzir", "Vəzir ən qiymətli hücum fiqurunuzdur, ona görə rəqib at və filləri ona tempo ilə (pulsuz inkişaf qazanaraq) hücum edəcək. Ağ indicə 2.Qh5 oynadı, ...Qxe5+ təhdidi edir və f7-yə baxır. Panikaya düşməyin — tempo ilə inkişaf edin!"),
            tk("Qara kimi növbə sizdədir", "e5-i müdafiə edin və eyni zamanda fiqur çıxarın. Hansı at gedişi hər ikisini edir?",
               "Nc6 e5 piyadasını müdafiə edir və fiqur çıxarır.",
               "Düzdür! Həm müdafiə etdiniz, həm inkişaf etdiniz. İndi ağ vəziri qaçmalı olacaq, hər qazanılan tempo sizə xeyir verir.",
               wrong: "Bu, hücuma məruz qalan e5 piyadasının problemini həll etmir. Nc6 cəhd edin.")
        ]),
        "op-twice": AZLesson(title: "5. Vaxtı boş yerə itirməyin", subtitle: "Tempo və piyada gedişləri", steps: [
            st("Hər gediş vacibdir", "Debütdə hər gediş ya fiqur inkişaf etdirməli, ya mərkəz uğrunda mübarizə aparmalı, ya da rokirovkaya hazırlıq görməlidir. Qaçının: eyni fiquru iki dəfə oynamaq, kənar (a/h) piyadaları sürmək, vəzirlə 'pulsuz' piyada tutmaq və məqsədsiz çoxlu piyada gedişləri etmək."),
            st("Tempo = vaxt", "'Tempo' bir gediş vaxtıdır. Mənasız bir fikrə üç gediş sərf etsəniz, rəqibiniz üç fiqur çıxarıb siz hazır olmamış hücuma keçər. Təhdidlə inkişaf (məsələn, e5-ə hücum edən Nf3) tempo qazandırır, çünki rəqib cavab verməlidir.")
        ]),
        "op-checklist": AZLesson(title: "6. Debüt yoxlama siyahısı", subtitle: "Hər oyunda istifadə edin", steps: [
            st("Bu altısını əzbərləyin", "1) Piyadalarla mərkəzə nəzarət edin. 2) Əvvəlcə atları, sonra filləri inkişaf etdirin. 3) Tez rokirovka edin. 4) Vəziri erkən çıxarmayın. 5) Eyni fiquru iki dəfə oynamayın. 6) Qalalarınızı birləşdirin (bütün yüngül fiqurlar və vəzir birinci cərgədən çıxıb)."),
            st("Hər gedişdən əvvəl soruşun…", "'Rəqibimin təhdidi nədir?', sonra 'Bu gediş mənim mövqeyim üçün nə edir?' İkinci sualın cavabı 'heç nə'dirsə, daha yaxşı gediş axtarın.")
        ]),
        "op-black": AZLesson(title: "7. Qara ilə oyun", subtitle: "1.e4 və 1.d4-ə cavab", steps: [
            tk("1.e4-ə cavab", "Qara kimi dərhal mərkəz uğrunda mübarizə aparın. 1.e4-ə yaxşı cavablar: 1...e5 (klassik), 1...c5 (Siciliya), 1...e6 (Fransız) və 1...c6 (Karo-Kann). Birini seçin!",
               "Mərkəzdə və ya c xəttində piyadanı iki xana sürün.", "Möhkəm. Bunların hamısı hörmətli cavablardır."),
            tk("1.d4-ə cavab", "1.d4-ə qarşı mərkəzi tutmaq üçün 1...d5, ya da e4-ə nəzarət edib seçimləri açıq saxlamaq üçün 1...Nf6 oynayın.",
               "...d5 ilə piyadanı əks etdirin və ya atı f6-ya çıxarın.", "Yaxşı. Birinci gedişdən mərkəz uğrunda mübarizə aparırsınız.")
        ]),
        "op-traps": AZLesson(title: "8. Tələni görün (Leqalın matı)", subtitle: "7 gedişdə oyunu qazanmaq", steps: [
            st("Qurulma", "Leqalın tələsi sizin atınızı ...Bg4 ilə bağlayıb sonra vəzirinizi tutan oyunçulara qarşı işləyir. Ağ 1.e4 e5 2.Nf3 d6 3.Bc4 Bg4 4.Nc3 g6 oynayıb. Vəzirə hücum etmək olar kimi görünür... amma ağın sürprizi var."),
            tk("5.Nxe5!", "Vəziri qurban verin! Bağlanmış atla piyadanı vurun. Qara vəziri ...Bxd1 ilə tutsa, gözəl mat gəlir.",
               "f3-dəki at e5-i vurur.", "Nxe5! İndi ...Bxd1 olsa, c4-dəki fil zərbə vurur."),
            tk("6.Bxf7+", "Qara vəziri tutdu. İndi fil şah verir.",
               "Fillə f7 piyadasını vurun.", "Bxf7+ Ke7 — və indi son gediş…"),
            tk("7.Nd5#", "e7-dəki qara şah öz fiqurları ilə sıxışdırılıb. Sakit at gedişi işi bitirir.",
               "c3-dəki at d5-ə tullanır.", "Nd5#! Leqalın matı. Dərs: vəziri vurmazdan əvvəl bunun nəyə yol açdığını yoxlayın.")
        ]),

        // MARK: Tactics
        "t-fork": AZLesson(title: "Çəngəl", subtitle: "Eyni anda iki hədəfə hücum", steps: [
            st("Çəngəl nədir?", "Çəngəl — bir fiqurun eyni anda iki (və ya daha çox) rəqib fiqurunə hücum etməsidir. Rəqib yalnız birini xilas edə bilər. Atlar çəngəl ustalarıdır: onların L şəkilli tullanışı bağlana bilmir və qeyri-adi hücum şəkli var."),
            tk("Çəngəli tapın", "Hansı at gedişi şaha və vəzirə eyni anda hücum edir?",
               "e7-dən şah verin — sonra c6-dakı vəzirə baxın.", "Ne7+! Şah qaçmalıdır, vəzir isə itir. Bu 'kral çəngəli'dir."),
            st("Çəngəl yoxlama siyahısı", "Hər gedişdən əvvəl soruşun: 'Fiqurlarımdan biri iki hədəfə hücum edə bilərmi?' Xüsusilə rəqib şahının yanındakı xanalara at tullanışlarına, iki fiquru vuran piyada gedişlərinə və şahı və müdafiəsiz fiquru vuran vəzir çəngəllərinə baxın.")
        ]),
        "t-pin": AZLesson(title: "Bağlama", subtitle: "Fiquru yerində dondurun", steps: [
            st("Nisbi bağlama", "Bağlama — arxasında daha qiymətli fiqur olduğu üçün yerindən tərpənə bilməyən (və ya tərpənməməli olan) fiqura hücumdur. Arxadakı fiqur şahdırsa, bu mütləq bağlamadır: bağlanmış fiqur qanuni olaraq gedə bilməz. Vəzir və ya başqa fiqurdursa, bu nisbi bağlamadır."),
            tk("Atı bağlayın", "Filinizi elə yerləşdirin ki, qaranın f6 atı vəzirə qarşı bağlansın.",
               "c1-dəki fil diaqonal boyunca g5-ə gedə bilər.", "Bg5! f6-dakı at vəzirə qarşı bağlanıb — o gedərsə, vəziri alırsınız."),
            tk("Mütləq bağlama", "İndi mütləq bağlama. c6 atını şaha qarşı bağlayın.",
               "Fil b5-ə gedir — c6 atı və e8 şahı ilə eyni xəttdə.", "Bb5 — Rui Lopes! At donub: onu oynatmaq şahı şaha məruz qoyar.")
        ]),
        "t-skewer": AZLesson(title: "Şiş", subtitle: "Tərsinə bağlama", steps: [
            st("Şiş", "Şiş — gediş etməli olan qiymətli fiquru vurur və arxasındakı daha az qiymətli (və ya eyni qiymətli) fiquru açıq qoyur. Qala, fil və vəzir xətt boyunca gəzdiyi üçün şişləyir."),
            tk("Şahı və vəziri şişləyin", "Şahı gedişə məcbur edən şah verin, sonra vəziri alın.",
               "Ra7+ şaha 7-ci cərgə boyunca hücum edir — vəzir onun arxasındadır.", "Ra7+! Şah getdikdən sonra Rxh7 vəziri qazanır.")
        ]),
        "t-discovered": AZLesson(title: "Açılmış hücum", subtitle: "Birini oynayın, digərini açın", steps: [
            st("Eyni anda iki təhdid", "Açılmış hücum — fiquru oynayanda onun arxasındakı fiqurun hücumunu açmağınızdır. Oynanan fiqur öz təhdidini də yarada bilər, beləliklə rəqibin eyni anda iki problemi olur. Açılmış şah xüsusilə güclüdür: şah cavab verməlidir, oynanan fiqur isə sərbəst ziyan vura bilər."),
            tk("Açılmış hücumu tapın", "Atı elə oynayın ki, qaladan açılmış şah versin və vəzirə hücum etsin.",
               "c6-dan at d8-ə hücum edir — qala üçün e xətti isə açılır.", "Nc6+! Qaladan şah, vəzirə hücum. Qara hər ikisinin öhdəsindən gələ bilməz.")
        ]),
        "t-hanging": AZLesson(title: "Səhv yoxlaması", subtitle: "Fiqur vermə səhvini dayandırın", steps: [
            st("Oyun itirməyin №1 səbəbi", "Master səviyyəsindən aşağıda oyunların əksəriyyəti müdafiəsiz qalmış sadə bir fiqurla həll olunur. Hər gedişdən əvvəl bu yoxlamanı edin: 1) Gedişim nəyi müdafiəsiz qoyur? 2) Rəqibin son gedişi nəyi təhdid edir? 3) O, mənim nəyimi pulsuz vura bilər?"),
            st("Şahlar, Vurmalar, Təhdidlər", "Gediş axtararkən bu ardıcıllıqla baxın: bütün şahlar, bütün vurmalar, bütün təhdidlər — həm sizin, həm rəqibin. Bu kiçik vərdiş demək olar ki, hər taktikanı tapır və əksər səhvlərin qarşısını alır.")
        ]),
        "t-deflect": AZLesson(title: "Yayındırma və müdafiəçini aradan qaldırma", subtitle: "Qoruyanı uzaqlaşdırın", steps: [
            tk("Kim qoruyur?", "Qaranın birinci cərgəni yeganə qoruyanı e8-dəki qaladır. Onu getməyə məcbur etsəniz və ya alsanız, mat gəlir. Vəziri təklif edin!",
               "d8-də şah — qala onu vurmalıdır.", "Qd8+! Qara vurmalıdır: ...Rxd8."),
            tk("Bitirin", "Qala birinci cərgəni müdafiədən çıxdı və indi d8-dədir, amma sizin qalanız onu matla vura bilər.",
               "Qala d8-i vurur.", "Rxd8#! Yayındırma qurbanı.")
        ]),
        "t-double": AZLesson(title: "İkiqat şah", subtitle: "Eyni anda iki şah", steps: [
            tk("Ən məcburi gediş", "İkiqat şah — açılmış şahdır, burada gedən fiqur da şah verir. Yalnız şah gedə bilər, ona görə bağlamaq və ya vurmaq mümkün deyil. Burada şahın xanası yoxdur: atla bitirin.",
               "Atı elə oynayın ki, e8-ə şah versin və e1-dəki qalanı açsın.", "Nd6# (və ya Nf6#): ikiqat şah və mat.")
        ]),
        "t-promo": AZLesson(title: "Çevrilmə taktikası", subtitle: "Şahla vəzir", steps: [
            tk("Yeddinci cərgədəki piyada", "Vəzir olmağa bir addımı qalan piyada böyük təhdiddir. Bəzən çevrilmə eyni zamanda mat da verir. Qara şah öz piyadalarının arxasında qalıb — şahla çevirin!",
               "Piyadanı e8-ə sürün və vəzir və ya qala seçin.", "e8=Q#! Həmişə baxın: piyada tempo ilə çevrilə bilərmi?")
        ]),

        // MARK: Mates
        "m-back": AZLesson(title: "Son cərgə matı", subtitle: "Ən çox rast gəlinən mat", steps: [
            tk("Qapalı şah", "Şah öz piyadalarının arxasında birinci cərgədə qalanda, həmin cərgə boyunca qala və ya vəzirlə verilən şah mat ola bilər. Siz qarasınız. Zərbəni vurun!",
               "Qalanı açıq d xətti ilə d1-ə sürüşdürün.", "Rd1#! Ağın öz piyadaları şahı bağlayır. Oyunlarınızda şahınıza 'hava' (h3 və ya g3) verməyi unutmayın.")
        ]),
        "m-scholar": AZLesson(title: "Məktəbli matı", subtitle: "Görün, dayandırın", steps: [
            tk("Məşhur tələ", "Vəzir və fil f7-yə qarşı birləşir — qaranın ən zəif xanası, çünki yalnız şah müdafiə edir. Bitirin!",
               "Vəzirlə f7-ni vurun — fil onu qoruyur.", "Qxf7#! Qara kimi bundan qaçmaq üçün ...Nc6 və ...g6 ilə inkişaf edin.")
        ]),
        "m-ladder": AZLesson(title: "Nərdivan (iki qala)", subtitle: "Cərgələri bir-bir kəsin", steps: [
            tk("Şahı kəsin", "İki qala çılpaq şahı növbə ilə mat edə bilər: biri cərgəni kəsir, digəri növbəti cərgədə şah verir. Qalalardan birini 7-ci cərgəyə qoymaqla başlayın.",
               "Ra7 7-ci cərgəni kəsir. Şah 8-ci cərgədə qalır.", "İndi şah yalnız 8-ci cərgə boyunca gəzə bilər."),
            tk("Mat verin", "Qara şah g8-ə çəkildi. İndi digər qalanız 8-ci cərgədə şah verir — 7-ci cərgə artıq kəsilib.",
               "Rb8 8-ci cərgə boyunca şah verir.", "Rb8#! İki qala şahı nərdivanla qalxırmış kimi lövhədən qaldırır.")
        ]),
        "m-queen": AZLesson(title: "Şah + vəzir matı", subtitle: "Komanda işi", steps: [
            tk("Şahınızdan istifadə edin", "Tək vəzir mat edə bilməz; ona şahın köməyi lazımdır. Burada şahınız artıq a7, b7 və b8-i örtür. Şahın qaça bilməyəcəyi şahla bitirin.",
               "h8-dən 8-ci cərgə boyunca şah.", "Qh8#. Əlavə material olanda həmişə şahınızı yaxınlaşdırın: endşpildə o, döyüşən fiqurdur.")
        ]),
        "m-smothered": AZLesson(title: "Boğulmuş mat", subtitle: "At və qapalı şah", steps: [
            tk("Dostları ilə əhatə olunmuş", "Şah öz fiqurları ilə əhatələndikdə at şahı mat edə bilər — çünki atı bağlamaq mümkün deyil və hər şeyin üstündən tullanır.",
               "f7-dəki at h8-ə hücum edir.", "Nf7#. Şah gedə bilməz: g8, g7 və h7 öz adamları ilə doludur.")
        ]),
        "m-arabian": AZLesson(title: "Ərəb matı", subtitle: "Küncdə qala + at", steps: [
            tk("At qalanı qoruyur", "Küncdə şahın yanındakı qalanı at qoruyur. f6-dakı at g8 və h7-ni örtür, ona görə Rh7 mat edir.",
               "Qalanı 7-ci cərgə boyunca h7-yə sürüşdürün.", "Rh7#! At qalanı qoruyur və g8-i əlindən alır.")
        ]),
        "m-kiss": AZLesson(title: "Vəzir öpüşü", subtitle: "Vəzir şahın yanında, qorunur", steps: [
            tk("Qorunan vəzir", "Şahın yanındakı vəzir, başqa fiqur onu qoruyursa, matdır. d4-dəki fil g7-yə baxır. Vəziri ora qoyun.",
               "Vəzir çəpinə g7-yə addımlayır.", "Qg7#! Şah qorunan vəziri ala bilməz.")
        ]),

        // MARK: Endgames
        "e-king": AZLesson(title: "Şahınızı fəallaşdırın", subtitle: "Şah döyüşçüyə çevrilir", steps: [
            st("Şah irəli çıxır", "Debüt və orta oyunda şahınız gizlənir. Vəzirlər getdikdə və az fiqur qaldıqda mat təhdidləri yox olur və şah güclü fiqura çevrilir: onu mərkəzə və piyadalara doğru aparın.")
        ]),
        "e-kp": AZLesson(title: "Şah və piyada: açar xanalar", subtitle: "Şah öndə olanda qalib gəlin", steps: [
            tk("Şah piyadanın qarşısında", "Şah və piyada endşpilində şahı piyadanın önündə (6-cı cərgədə və ya yuxarıda) olan tərəf qalib gəlir. Ağın şahı artıq e6-dadır, piyadanın yolundan iki xana aralı. Piyada ilə yox, şahla irəli çıxın.",
               "Şahı d6 və ya f6-ya yana aparın və oppozisiyanı saxlayın.",
               "Düzdür! Şahla yer qazanın; piyada sonra evə yürüyər. e6 ilə tələsmək yalnız pat fəndləri ilə heç-heçəyə aparır.",
               wrong: "Dayanın — piyada gedişləri qələbəni korlaya bilər. Əvəzində şahı piyadanın ətrafından aparın."),
            st("Oppozisiya", "Şahlar heç vaxt yan-yana dayana bilməz. Şahlar arasında bir xana qalaraq üz-üzə dayananda gediş növbəsi olmayan tərəfin 'oppozisiyası' var və o, digər şahı geri çəkilməyə məcbur edə bilər. Bu, demək olar ki, bütün piyada endşpillərinin açarıdır.")
        ]),
        "e-square": AZLesson(title: "Kvadrat qaydası", subtitle: "Şah piyadanı tuta bilərmi?", steps: [
            tk("Kvadratı çəkin", "Piyadanın çevrilməsi üçün neçə gediş lazım olduğunu sayın və piyadadan vəzir olma cərgəsinə kvadrat çəkin. Müdafiə edən şah kvadrata girə bilərsə (və ya gediş növbəsi ilə içindədirsə), piyadanı tutur. Burada gediş qaradadır, d6-dakı şah a5–a8–d8–d5 kvadratının içindədir.",
               "Şahı a xəttinə doğru aparın.", "Şah vaxtında çatır — piyada tutulacaq.", wrong: "Çox yavaş. Şahı piyadaya doğru aparın.")
        ]),
        "e-rook": AZLesson(title: "Qala endşpilləri", subtitle: "Qalalar keçid piyadanın arxasında olmalıdır", steps: [
            st("Fəal qalalar qazanır", "Qızıl qaydalar: qalanı keçid piyadanın (sizin və ya rəqibin) arxasına qoyun, onu fəal saxlayın (passiv müdafiə etməyin) və rəqib şahı xətt və ya cərgə boyunca kəsin. 'Bütün qala endşpilləri heç-heçədir' — mifdir: fəallıq həll edir."),
            st("İki əsas mövqe", "Lucena (4-cü cərgədə qala ilə qələbə körpüsü qurma üsulu) və Filidor (3-cü cərgədə qala ilə müdafiə) mövqelərini öyrənin. Üstünsünüzsə, Lucena əldə etməyə çalışın. Pisinizsə, Filidora çalışın.")
        ]),
        "e-kq": AZLesson(title: "Şah və vəzir şaha qarşı", subtitle: "Şahı qapalı edin", steps: [
            tk("At gedişi qaydası", "Vəziri rəqib şahından at gedişi qədər aralı qoyun: o, pat yaratmadan xanaları əlindən alır. Sonra öz şahınızı yaxınlaşdırın və təkrarlayın. Burada qara şah e5-dədir. Şahdan bir at tullanışı aralı vəzir gedişi tapın.",
               "Qd3 və ya Qg6 hər ikisi e5-dən at gedişi qədər aralıdır.", "Mükəmməl: şah məhdudlaşdırıldı. İndi öz şahınızı yaxınlaşdırın.")
        ]),
        "e-stale": AZLesson(title: "Patdan qaçın!", subtitle: "Qalib gəlmək, heç-heçə yox", steps: [
            tk("Şaha gediş buraxın", "Çox üstün olanda ən çox rast gəlinən səhv rəqibi pata salmaqdır. Gediş etməzdən əvvəl yoxlayın: düşmən şahının qanuni gedişi var, yoxsa şah altındadır? Burada 1.Qf7?? pat olardı. Əvəzində mat verən gedişi tapın.",
               "8-ci cərgə boyunca şah verin.", "Qe8#! Şahınız g7 və h7-ni örtür.")
        ]),

        // MARK: Strategy
        "s-think": AZLesson(title: "Düşünmə qaydası", subtitle: "Hər gedişdə nə etməli", steps: [
            st("Qayda", "1) Rəqibin son gedişinə baxın: nəyə hücum edir və ya nəyi təhdid edir? 2) Öz şahlarınızı, vurmalarınızı və təhdidlərinizi yoxlayın. 3) 2–3 namizəd gediş seçin. 4) Hər biri üçün soruşun: 'Rəqibim cavabında nə edə bilər?'. 5) Səhv yoxlaması edin, sonra oynayın. Bu 30 saniyə çəkir və hər hansı debütdən çox oyun qazandırır."),
            st("Ən vacibi", "Həmişə təhlükəsizlik yoxlaması ilə bitirin: oynadığım fiqur hələ də qorunurmu? Gedişim başqa nəyisə müdafiəsiz qoyurmu? Şahımın hələ təhlükəsiz sığınacağı varmı?")
        ]),
        "s-material": AZLesson(title: "Material və dəyişmələr", subtitle: "Piyada = 1, yüngül fiqur = 3, qala = 5, vəzir = 9", steps: [
            st("Dəyişməzdən əvvəl sayın", "Piyada 1, at 3, fil 3, qala 5, vəzir 9. Materialda öndəsinizsə, fiqurları (piyadaları yox) dəyişin: sadələşmə üstünlüyünüzü gücləndirir. Geridəsinizsə, dəyişmələrdən qaçın və gərginlik və mürəkkəblik saxlayın. İki yüngül fiqur adətən qala və piyadadan yaxşıdır.")
        ]),
        "s-pawns": AZLesson(title: "Piyada strukturu", subtitle: "Mövqenin skeleti", steps: [
            st("Yaxşı və pis piyadalar", "Piyadalar geri gedə bilmir, ona görə hər piyada gedişi həmişəlikdir. Diqqət edin: ikiqat piyadalar (bir xətdə iki), təcrid olunmuş piyadalar (qonşu xətlərdə dost piyada yoxdur — zəiflik) və keçid piyadalar (rəqib piyadası dayandıra bilməz — güc). Ağın d5 piyadası burada keçiddir: 'keçid piyada irəli getməlidir', amma onu fiqurlarla dəstəkləyin.")
        ]),
        "s-files": AZLesson(title: "Fəal fiqurlar və açıq xətlər", subtitle: "Qalalar açıq xətləri sevir", steps: [
            st("Açıq xətti tutun", "Piyadası olmayan xətt açıqdır. Qalalar açıq xətlərdə olmalıdır, açıq xətdə ikiqat qalalar isə 7-ci cərgəyə soxula bilər. İnkişafdan sonra qalalarınızı vacib xətlərə, yüngül fiqurlarınızı isə piyada ilə bağlanmamış diaqonallara qoyun.")
        ]),
        "s-king": AZLesson(title: "Şahın təhlükəsizliyi", subtitle: "Rəqibinkini vurun, öz şahınızı qoruyun", steps: [
            st("Sığınacağı saxlayın", "Rokirovkadan sonra şahınızın önündəki piyadaları (f, g, h) sürməzdən əvvəl iki dəfə düşünün. Oradakı hər piyada gedişi rəqibin istifadə edə biləcəyi boşluqlar yaradır. Rəqibin şahı açıq və fiqurlarınız inkişaf etmiş olanda hücum edin — və yalnız vəzirlə erkən hücum etməkdən çəkinin.")
        ]),
        "s-plan": AZLesson(title: "Üstünlükdən qələbəyə", subtitle: "Qalib gəlmək üçün sadə plan", steps: [
            st("Dörd addımda qələbə", "1) Kiçik üstünlük əldə edin (əlavə piyada, daha yaxşı struktur, daha təhlükəsiz şah, daha fəal fiqurlar). 2) Onu saxlayın: risk etməyin. 3) Əks-oyunu azaltmaq üçün fiqurları dəyişin. 4) Endşpildə keçid piyada və fəal şahla reallaşdırın. Hər oyundan sonra onu təkrar oynayın və oyunun dönüş nöqtəsi olan 1–2 gedişi tapın: ən sürətli inkişaf oradadır.")
        ]),
        "s-outpost": AZLesson(title: "Dayaq xanaları", subtitle: "Atlar üçün güclü xanalar", steps: [
            st("Mükəmməl xana", "Dayaq xanası — rəqib yarısında olan, heç bir rəqib piyadasının hücum edə bilmədiyi və öz piyadanızın dəstəklədiyi xanadır. Dayaq xanasındakı at tez-tez qaladan güclüdür. e5-dəki at d4 ilə dəstəklənir və qaranın ona hücum edəcək f və ya d piyadası yoxdur.")
        ]),
        "s-attack": AZLesson(title: "Şaha hücum", subtitle: "Nə vaxt və necə hücum etməli", steps: [
            st("Yalnız vəzirlə yox, fiqurlarla hücum", "Yalnız fiqurlarınız inkişaf edəndə və rəqib şahı açıq olanda hücuma başlayın. Müdafiəçilərdən çox hücumçu gətirin, şahın yanında xətlər açın (piyada atılışları və ya qurbanlarla) və öz şahınızı təhlükəsiz saxlayın. Hücum işləmirsə, daha çox fiqur atmaq əvəzinə mövqe planına keçin.")
        ]),
        "s-review": AZLesson(title: "Hər oyundan öyrənin", subtitle: "İnkişafın ən sürətli yolu", steps: [
            st("Oyundan sonra təhlil", "Hər oyundan sonra onu təkrar oynayın və qiymətin dəyişdiyi bir-iki gedişi tapın. Soruşun: nəyi qaçırdım — şahı, vurmanı, təhdidi? Nümunəni siyahınıza əlavə edin: son cərgə, çəngəllər, müdafiəsiz fiqurlar. Sonra həmin mövzuda tapmacalar həll edin. İnkişaf daha çox debüt əzbərləməkdən yox, təkrarlanan səhvləri düzəltməkdən gəlir.")
        ])
    ]

    static let openings: [String: AZOpening] = [
        "italian": AZOpening(
            name: "İtalyan oyunu",
            summary: "Klassika. Filinizi qaranın ən zəif nöqtəsinə (f7) yönəldin, güclü mərkəz qurun, rokirovka edin və oynayın.",
            ideas: ["e4 və sonra d3/d4 ilə mərkəzə nəzarət", "At və fili tez inkişaf etdirin", "6-cı gedişə qədər kiçik rokirovka edin"],
            notes: [
                "Mərkəzi tutun, vəzir və fil üçün xətlər açın.",
                "Qara da eynisini edir. Hər iki tərəf d4/e5/d5/e4 uğrunda mübarizə aparır.",
                "Təhdidlə inkişaf: at e5 piyadasına hücum edir.",
                "Qara e5-i müdafiə edir və fiqur çıxarır.",
                "İtalyan fili qaranın ən həssas xanası f7-yə baxır.",
                "Qara sizi təkrarlayır. Bu, Cuoko Piano ('sakit oyun')dur.",
                "Böyük piyada mərkəzi qurmaq və filə c2-də geri çəkilmə yeri vermək üçün d4-ə hazırlaşın.",
                "Qara fiqur çıxarır və e4-ə hücum edir.",
                "Sakit, möhkəm cavab. e4 qorunur, c1 fili isə sərbəstdir.",
                "Qara mərkəzi dəstəkləyir və c8 filini azad edir.",
                "Rokirovka! Şah təhlükəsiz, f1-dəki qala hazırdır. Növbəti: Nbd2, Re1, Bb3.",
                "Qara da rokirovka edir. Əzbərləmədən çox anlayışın həll etdiyi tarazlı mövqe."
            ]),
        "ruy": AZOpening(
            name: "Rui Lopes",
            summary: "'İspan oyunu'. Ağ e5-i qoruyan ata təzyiq edir və uzunmüddətli üstünlüklər qurur.",
            ideas: ["Bb5 e5-in müdafiəçisinə təzyiq edir", "Filinizi Ba4–b3 ilə saxlayın", "c3 və d4 ilə qurun"],
            notes: [
                "Əvvəlcə mərkəz.",
                "Simmetrik.",
                "e5-ə hücum edir və inkişaf edir.",
                "e5-i müdafiə edir.",
                "Hələlik heç nəyi bağlamır, amma e5-i qoruyan c6 atına təzyiq edir.",
                "Qara fildən nə istədiyini soruşur.",
                "Fili saxlayın. ...b5 olarsa, b3-ə çəkilir və a2–g8 diaqonalında qalır.",
                "Qara əks-hücuma keçir: e4-ə hücum.",
                "Rokirovka. ...Nxe4 olarsa, Re1 vaxt qazandırır və piyadanı geri alırsınız.",
                "Möhkəm inkişaf.",
                "e4-ü qala ilə qoruyun, fil və atı azad edin.",
                "Qara fili qovur.",
                "Fil f7-yə baxan güclü diaqonalda qalır.",
                "Qara e5-i dəstəkləyir.",
                "d4-ə hazırlıq. Bu, Qapalı Rui Lopesin əsas variantıdır.",
                "Hər iki tərəf tam inkişaf edib. Plan: d4, Nbd2–f1–g3."
            ]),
        "qg": AZOpening(
            name: "Vəzir qambiti",
            summary: "Ağ mərkəzə nəzarət üçün cinah piyadası təklif edir. Qara alsa, piyada mərkəzi və açıq xətlər əldə edirsiniz.",
            ideas: ["c4 d5-ə mübarizə aparır", "Nc3, Bg5, Nf3 ilə inkişaf", "c4-də tələsik geri vurmayın"],
            notes: [
                "Vəzirlə qorunan möhkəm mərkəz piyadası.",
                "Qara eyni xananı tutur.",
                "Vəzir qambiti: d5-ə cinah piyadası ilə hücum.",
                "Qəbul edilməmiş vəzir qambiti: qara d5-i saxlayır və möhkəm qalır.",
                "d5-ə təzyiqi artırın və inkişaf edin.",
                "Qara inkişaf edir və d5-i də müdafiə edir.",
                "f6 atını vəzirə qarşı bağlayın ki, d5 bir müdafiəçisini itirsin.",
                "Qara bağlamanı aradan qaldırır və rokirovkaya hazırlaşır.",
                "Mərkəzi möhkəmləndirin və f1 filini açın.",
                "Qara rokirovka edir.",
                "Son atı inkişaf etdirin. Siz də rokirovkaya hazırsınız."
            ]),
        "london": AZOpening(
            name: "London sistemi",
            summary: "Az nəzəriyyəli sistem: eyni quruluş demək olar ki, hər şeyə qarşı işləyir. Planları öyrənmək üçün idealdır.",
            ideas: ["e3-dən əvvəl Bf4", "d4, e3, c3 piyadaları; f3, d2 atları", "Rokirovka edin və e4 üçün oynayın"],
            notes: [
                "Mərkəzdə yer tutun.",
                "Qara əks etdirir.",
                "London fili — e3 onu bağlamazdan əvvəl piyada zəncirindən kənarda inkişaf etdirilir.",
                "Qara inkişaf edir.",
                "İndi fil təhlükəsizdir və f1 fili sərbəstdir.",
                "Möhkəm.",
                "Atı inkişaf etdirin və e5-ə nəzarət edin.",
                "Qara ağ xanalı filinizə mübarizə aparır.",
                "Fili saxlayın. ...Bxg3 olarsa, hxg3 qalanız üçün h xəttini açır.",
                "Qara rokirovka edir.",
                "İnkişafı tamamlayın. Növbəti: Nbd2, c3, O-O və e4."
            ]),
        "sicilian": AZOpening(
            name: "Siciliya müdafiəsi",
            summary: "Qaranın 1.e4-ə ən iddialı cavabı: cinah piyadası ilə d4 üçün mübarizə aparın və qeyri-simmetrik oyun hədəfləyin.",
            ideas: ["...c5 cinah piyadasını ağın mərkəz piyadasına dəyişir", "Tez inkişaf edin və açıq d xəttinə diqqət yetirin", "Vəzir cinahında əks-oyun"],
            notes: [
                "Ağ şah piyadası ilə başlayır.",
                "Siciliya: ağı təkrarlamadan d4-ə nəzarət.",
                "Ağ inkişaf edir və d4-ə hazırlaşır.",
                "c8 filini açın və ...Nf6-nı təhlükəsiz hazırlayın.",
                "Ağ mərkəzi açır. Bu, Açıq Siciliyanın əsas ideyasıdır.",
                "c piyadanızı ağın d piyadasına dəyişin — qeyri-simmetrik struktur.",
                "Ağ atla geri vurur.",
                "e4-ə hücum edin və inkişaf edin.",
                "e4-ü müdafiə edin.",
                "Najdorf: Nb5/Bb5-in qarşısını alın, ...e5 və ya ...b5-ə hazırlaşın. Çempionların sevimlisi."
            ]),
        "french": AZOpening(
            name: "Fransız müdafiəsi",
            summary: "Möhkəm və strateji. Qara piyada zənciri qurur və sonra ...c5 ilə mərkəzə zərbə vurur.",
            ideas: ["...e6 və ...d5 daş kimi möhkəm mərkəz verir", "...c5 ilə ağ zəncirin bünövrəsinə zərbə", "c8-dəki 'pis' fillə ehtiyatlı olun"],
            notes: [
                "Ağ şah piyadası ilə başlayır.",
                "...d5-ə hazırlıq. e6 piyadası bir az passivdir, amma çox möhkəmdir.",
                "Ağ klassik mərkəzi qurur.",
                "e4 piyadasına dərhal mübarizə.",
                "e4-ü fiqurla müdafiə edin.",
                "e4-ə yenidən hücum.",
                "Atı vəzirə qarşı bağlayın və d5-ə təzyiq edin.",
                "Bağlamanı pozun və rokirovkaya hazırlaşın.",
                "Ağ yer qazanır və f6 atına hücum edir.",
                "Geri çəkilin. Növbəti hədəf: d4-ə hücum üçün ...c5 və ...Nc6."
            ]),
        "caro": AZOpening(
            name: "Karo-Kann müdafiəsi",
            summary: "Çox sağlam: qara ...c6 ilə ...d5-i hazırlayır və ağ xanalı filini fəal saxlayır.",
            ideas: ["...c6 ...d5-i dəstəkləyir", "Filinizi ...e6-dan əvvəl f5/g6-ya inkişaf etdirin", "Sadə planlar, az tələ"],
            notes: [
                "Ağ şah piyadası ilə başlayır.",
                "c6 piyadasının dəstəyi ilə ...d5-ə hazırlıq.",
                "Ağ mərkəzi tutur.",
                "e4-ə hücum.",
                "Piyadanı müdafiə edin.",
                "Gərginliyi aradan qaldırmaq üçün dəyişmə.",
                "Ağ geri vurur.",
                "Karo-Kannın əsas məqamı: 'pis' fili piyada zəncirinin kənarında inkişaf etdirin.",
                "At fili vurmaq təhdidi edir.",
                "Fili saxlayın. Qaranın çox möhkəm mövqeyi və sağlam piyada strukturu var."
            ]),
        "scholar": AZOpening(
            name: "Məktəbli matından müdafiə",
            summary: "f7-yə vəzir və filin sürətli hücumu. Ondan müdafiə olmağı və ağın erkən vəzirini cəzalandırmağı öyrənin.",
            ideas: ["f7-ni müdafiə edin və tempo ilə inkişaf edin", "Erkən vəzir macəraları vaxt itirir", "Panikaya düşməyin: hücum edənin fiqurları tükənir"],
            notes: [
                "Normal başlanğıc.",
                "Bərabər mərkəz.",
                "Vəzir erkən çıxır, e5-ə hücum edir və f7-yə baxır.",
                "e5-i müdafiə edin və fiqur çıxarın. Yaxşı prinsip: tempo ilə inkişaf.",
                "İndi Qxf7# təhdidi var!",
                "Vəzirə hücum edin və diaqonalı bağlayın. Qxf7# imkanı verən ...Nf6??-dan yaxşıdır.",
                "Vəzir geri çəkilir və yenə f7-yə baxır.",
                "Tempo ilə inkişaf edin və hər şeyi örtün. Qara artıq üstündür: ağ vaxt itirib."
            ])
    ]

    static let puzzles: [String: AZPuzzle] = [
        "p1": AZPuzzle(title: "Son cərgə matı", theme: "Mat",
            hint: "Qara şah öz piyadalarının arxasında qapalıdır. Hansı qala gedişi 8-ci cərgə boyunca şah verir?",
            explanation: "Ra8# — f7, g7 və h7 piyadaları şahın qaçış xanalarını əlindən alır. Şahınıza həmişə 'hava' (h3 kimi piyada gedişi) verin ki, bu sizin başınıza gəlməsin."),
        "p2": AZPuzzle(title: "Məktəbli matı", theme: "Mat",
            hint: "Vəzir və fil eyni zəif piyadaya — şahın yanındakı piyadaya — hücum edir.",
            explanation: "Qxf7# — f7 piyadasını yalnız şah qoruyur, c4-dəki fil isə vəziri qoruyur. Yeni başlayanlar buna düşür; indi onu cəzalandıra (və ondan qaça) bilərsiniz."),
        "p3": AZPuzzle(title: "Boğulmuş mat", theme: "Mat",
            hint: "Şah öz fiqurları ilə əhatələnib. Yalnız at şahla içəri tullana bilər.",
            explanation: "Nf7# — şah öz qalası və piyadaları ilə boğulub, atları isə bağlamaq olmur."),
        "p4": AZPuzzle(title: "Vəzir və şah", theme: "Mat",
            hint: "Şahınız artıq a7, b7 və b8-i örtür. 8-ci cərgə boyunca şah verin.",
            explanation: "Qh8# — şah qaçış xanalarını örtür, vəzir uzaqdan şah verir. Şah + vəzir matları hər iki fiqurun birləşməsi ilə işləyir."),
        "p5": AZPuzzle(title: "Şahla vurma matı", theme: "Mat",
            hint: "Qala son cərgənin yeganə müdafiəçisidir. Onu şahla vursanız necə?",
            explanation: "Qxd8# — müdafiəçini vurmaq şah verir və şahın qaçış xanası yoxdur. Həmişə şahla vurmalara baxın."),
        "p6": AZPuzzle(title: "Nərdivan", theme: "Mat",
            hint: "Bir qala ilə 7-ci cərgəni kəsin, o biri 8-ci cərgədə mat versin.",
            explanation: "1.Ra7 Kg8 2.Rb8#. İki qala 'nərdivanla qalxır': biri cərgəni kəsir, digəri şah verir. Eyni ideya vəzir + qala ilə də işləyir."),
        "p7": AZPuzzle(title: "Kral çəngəli", theme: "Çəngəl",
            hint: "Hansı xana atınıza şaha və qalaya eyni anda hücum etməyə imkan verir?",
            explanation: "Nc7+ şahı və a8 qalasını çəngəlləyir. Şah getməlidir, siz Nxa8 ilə qalanı alırsınız. Atlar çəngəl ustasıdır, çünki L şəkilli hücumlarını əksər fiqurlar nəzərə almır."),
        "p8": AZPuzzle(title: "Piyada çəngəli", theme: "Çəngəl",
            hint: "Piyada eyni anda iki fiqura hücum edə bilər — onu hər iki ata zərbə vuracaq yerə sürün.",
            explanation: "d5! c6 və e6 atlarına eyni anda hücum edir. Heç biri piyadanı ala bilmir, siz fiqur qazanırsınız. Piyada çəngəlləri gözdən qaçır, çünki piyada 'ən kiçik' fiqurdur."),
        "p9": AZPuzzle(title: "Fil şişi", theme: "Şiş",
            hint: "Şaha diaqonal boyunca şah verin — vəzir onun arxasında gizlənib.",
            explanation: "Bh3+ şaha hücum edir; o kənara çəkiləndə Bxc8 vəziri qazanır. Şiş tərsinə bağlamadır: daha qiymətli fiqur öndədir."),
        "p10": AZPuzzle(title: "Açılmış şah", theme: "Açılmış hücum",
            hint: "e1-dəki qalanız öz atınızın arxasında ilişib. At vurmaqla gedərsə, qala şah verir.",
            explanation: "Nxd7+ vəziri vurur və eyni anda qaladan şahı açır. Qara şahı həll etməlidir, beləliklə vəziri atın qiymətinə qazanırsınız."),
        "p11": AZPuzzle(title: "Ərəb matı", theme: "Mat",
            hint: "f6-dakı at artıq g8 və h7-ni örtür. Qala şahın yanındakı hansı xanaya çata bilər?",
            explanation: "Rh7# — qalanı at qoruyur və şahın xanası qalmır. Bu künc modelinə Ərəb matı deyilir."),
        "p12": AZPuzzle(title: "Vəzir öpüşü", theme: "Mat",
            hint: "Vəziri şahın elə yanına qoyun ki, fil onu qorusun.",
            explanation: "Qg7# — vəziri d4-dəki fil qoruyur, ona görə şah onu ala bilmir və bütün qaçış xanaları örtülüb."),
        "p13": AZPuzzle(title: "Çevrilmə ilə mat", theme: "Mat",
            hint: "Piyadanız son cərgəyə bir addımdadır. d8-dəki yeni vəzir son cərgəyə nə edir?",
            explanation: "d8=Q# (və ya d8=R#). Qara şah öz piyadaları ilə sıxılıb, ona görə yeni fiqur mat verir. Çevrilmə yalnız vəzir qazanmaq yox, taktika da ola bilər."),
        "p14": AZPuzzle(title: "Müdafiəçini yayındırın", theme: "Yayındırma",
            hint: "Son cərgəni yalnız d8-dəki qala qoruyur. Onu e8-də nəsə vurmağa məcbur etsəniz necə?",
            explanation: "1.Qe8+ Rxe8 2.Rxe8#. Vəzir qurbanı yeganə müdafiəçini yayındırır, qalanız isə işi bitirir."),
        "p15": AZPuzzle(title: "Vəzir qurbanı, boğulmuş mat", theme: "Mat",
            hint: "Vəziri g8-də qurban verin — fil onu qoruyur — qala vurmalı və öz şahını bağlamalıdır.",
            explanation: "1.Qg8+ Rxg8 2.Nf7#. Klassik boğulmuş mat: qala vurduqdan sonra şah öz fiqurları ilə əhatələnir və at mat edir."),
        "p16": AZPuzzle(title: "Vəzir çəngəli", theme: "Çəngəl",
            hint: "Şaha diaqonal boyunca şah verin — və vəzirin 5-ci cərgə boyunca nə gördüyünə baxın.",
            explanation: "Qh5+ şahı və c5-dəki müdafiəsiz fili çəngəlləyir. Qara şaha cavab verməlidir, sonra filini alırsınız. Vəzir çəngəlləri açıq fiqurları qazanır — əvvəlcə vəzirinizin təhlükəsiz olduğunu yoxlayın."),
        "p17": AZPuzzle(title: "Qala şişi", theme: "Şiş",
            hint: "Şaha d xətti boyunca şah verin; qala onun arxasında gizlənib.",
            explanation: "Rd1+ şaha hücum edir və o kənara çəkiləndə Rxd8 qalanı qazanır. Şah (daha qiymətli fiqur) öndədir, ona görə əvvəl o getməlidir."),
        "p18": AZPuzzle(title: "Piyada bağlanmış ata hücum edir", theme: "Bağlama",
            hint: "c6-dakı at bağlanma səbəbindən gedə bilmir. Ona kiçik bir fiqurla hücum edin.",
            explanation: "d5! Bağlanmış at piyadadan qaça bilməz: onu oynatmaq şahı açardı. Piyadaya qarşı fiqur qazanırsınız. Bağlanmış fiqurlara piyadalarla hücum edin.")
    ]
}

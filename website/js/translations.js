// translations.js
// All website texts in two languages.
// Every element with data-i18n="some.key" in index.html gets its text from here.
// The brand name "F!en" is kept in Latin letters in Arabic, as the design requires.

const translations = {
  en: {
    skip: "Skip to content",
    menu: "Open menu",

    "nav.home": "Home",
    "nav.about": "About",
    "nav.how": "How It Works",
    "nav.features": "Features",
    "nav.nearby": "Around You",
    "nav.faq": "FAQ",
    "nav.download": "Download app",

    "store.getItOn": "GET IT ON",
    "store.downloadOn": "Download on the",

    "hero.pill": "The Lost & Found mobile app",
    "hero.title1": "Lost Something? Let's Find Its",
    "hero.title2": "Way Home.",
    "hero.lead":
      "F!en connects people who have lost belongings with those who have found them, using AI-powered matching to make reunions easier.",
    "hero.note": "Find, post and chat in the mobile app.",
    "hero.chip": "Possible match",

    "about.eyebrow": "ABOUT F!EN",
    "about.title": "A shared way back.",
    "about.p1":
      "When something goes missing, descriptions end up scattered across group chats and social posts. F!en gives lost and found items one organized place in a dedicated mobile app.",
    "about.p2":
      "Whether you lost an item or found one, you can publish a post and review possible AI matches in the app.",
    "about.lostTitle": "I lost something",
    "about.lostText": "Describe what's missing so the finder can recognize it.",
    "about.foundTitle": "I found something",
    "about.foundText": "Create a Found post to help the owner locate it.",

    "how.eyebrow": "HOW IT WORKS",
    "how.title": "Four steps to a return.",
    "how.lead":
      "From the first post to a confirmed handover. Everything happens in the app.",
    "how.s1t": "Report",
    "how.s1p":
      "Publish a Lost or Found post in the mobile app. Add a useful description and a general location.",
    "how.s2t": "Discover",
    "how.s2p":
      "Explore available posts. Narrow your search by category, date, or location.",
    "how.s3t": "Match",
    "how.s3p":
      "F!en suggests Lost and Found posts that may describe the same item.",
    "how.s4t": "Reconnect",
    "how.s4p":
      "Message the other person in the app and confirm handover together.",

    "features.eyebrow": "FEATURES",
    "features.title": "A better way to find what matters.",
    "features.lead":
      "Tools to post, search, verify details, and arrange a return from your phone.",
    "features.f1t": "Lost & Found Posts",
    "features.f1p":
      "Post what you lost or what you found, with details that help others recognize it.",
    "features.f2t": "AI-Powered Matching",
    "features.f2p":
      "Get suggestions based on item details, category, date, and location.",
    "features.f3t": "Smart Search & Filters",
    "features.f3p": "Narrow results by governorate, city, category, and date.",
    "features.f4t": "In-App Communication",
    "features.f4p":
      "Discuss details and arrange a return without sharing your phone number.",
    "features.f5t": "Notifications",
    "features.f5p":
      "Keep up with possible matches, new messages, and handover requests.",
    "features.f6t": "Handover Confirmation",
    "features.f6p":
      "Both people confirm before the related posts are marked completed.",
    "features.f7t": "Organized Categories",
    "features.f7p":
      "Find bags, electronics, keys, and other items in clear categories.",
    "features.f8t": "Privacy Protection",
    "features.f8p":
      "Your personal contact information stays private. Sensitive documents have extra safeguards.",

    "nearby.eyebrow": "LOST & FOUND AROUND YOU",
    "nearby.title": "Lost & Found Around You",
    "nearby.lead":
      "Search for your city and see how many reports were published there.",
    "nearby.label": "City name",
    "nearby.placeholder": "e.g. Damanhur",
    "nearby.search": "Search",
    "nearby.caption": "Reports in the selected city",
    "nearby.colType": "Report type",
    "nearby.colCount": "Count",
    "nearby.total": "Total reports",
    "nearby.lost": "Lost",
    "nearby.found": "Found",
    "nearby.recent": "Recent reports",
    "nearby.errRequired": "Please type a city name.",
    "nearby.errShort": "The city name must be at least 2 characters.",
    "nearby.loadingCities": "Searching for cities...",
    "nearby.noCities": "No cities found. Try another spelling.",
    "nearby.cityError":
      "Could not search for cities. Check your connection and try again.",
    "nearby.chooseCity": "Choose your city from the list.",
    "nearby.selected": "Selected city:",
    "nearby.loadingStats": "Loading reports...",
    "nearby.statsError":
      "Could not load reports from F!en right now. Please try again later.",
    "nearby.notEgypt": "This service currently covers cities in Egypt only.",
    "nearby.noMatch": "We could not match this city with F!en locations.",
    "nearby.empty": "No reports have been published in this city yet.",

    "preview.eyebrow": "APP PREVIEW",
    "preview.title": "Take a look inside F!en.",
    "preview.lead":
      "See the actual mobile app, from the home feed to a conversation about a found item.",
    "preview.in": "IN THE APP",
    "preview.p1t": "Home",
    "preview.p1p": "Get oriented and see recent posts.",
    "preview.p2t": "Browse",
    "preview.p2p": "Search and filter active posts.",
    "preview.p3t": "Create Post",
    "preview.p3p": "Choose whether you lost or found an item.",
    "preview.p4t": "AI Match",
    "preview.p4p": "Compare details before getting in touch.",
    "preview.p5t": "Chat",
    "preview.p5p": "Discuss the item and coordinate its return.",
    "preview.p6t": "Profile",
    "preview.p6p": "Manage your posts and preferences.",

    "privacy.eyebrow": "PRIVACY & TRUST",
    "privacy.title": "Share the item, not your private details.",
    "privacy.lead":
      "F!en helps you make contact while keeping personal information out of the public feed.",
    "privacy.t1": "Contact details stay private",
    "privacy.p1":
      "Use in-app messages. Your personal contact information isn't shown on public posts.",
    "privacy.t2": "Extra care for documents",
    "privacy.p2":
      "Sensitive categories don't allow photo uploads. Never share an ID number.",
    "privacy.t3": "Suggestions, not proof",
    "privacy.p3":
      "An AI match is a starting point. Verify identifying details before handing anything over.",
    "privacy.t4": "Report concerns",
    "privacy.p4":
      "Flag an inappropriate post or account for review directly in the app.",

    "faq.eyebrow": "FAQ",
    "faq.title": "Good to know.",
    "faq.lead":
      "Answers about finding items, getting in touch, and what to keep private.",
    "faq.q1": "What is F!en?",
    "faq.a1":
      "F!en is a mobile Lost & Found app. It helps people who lose items connect with the people who find them.",
    "faq.q2": "How does AI matching work?",
    "faq.a2":
      "F!en compares item details, category, date, and location to suggest Lost and Found posts that may describe the same item. A suggestion is a starting point, not proof.",
    "faq.q3": "Is F!en free to use?",
    "faq.a3":
      "Official pricing information will be available on the store pages when the app launches.",
    "faq.q4": "How do I report a lost item?",
    "faq.a4":
      'Open the app, tap the + button and choose "I lost an item". Add a description, category, date and a general location, then publish the post.',
    "faq.q5": "Can I report an item I found?",
    "faq.a5":
      "Yes. Create a Found post so the owner can recognize the item and get in touch.",
    "faq.q6": "How do I contact another user?",
    "faq.a6":
      "Use in-app messages. You can discuss the item and arrange a return without sharing your phone number.",
    "faq.q7": "How do I confirm a handover?",
    "faq.a7":
      "Both people confirm the handover in the app. After that, the related posts are marked completed.",
    "faq.q8": "Can everyone see my personal information?",
    "faq.a8":
      "No. Your contact details stay private and are not shown on public posts.",

    "contact.eyebrow": "CONTACT WITH US",
    "contact.title": "Have a question?",
    "contact.lead":
      "Send us a message. It opens WhatsApp with your text ready to send.",
    "contact.name": "Name",
    "contact.email": "Email",
    "contact.message": "Message",
    "contact.send": "Send on WhatsApp",
    "contact.errNameRequired": "Please enter your name.",
    "contact.errNameShort": "Your name must be at least 2 characters.",
    "contact.errEmailRequired": "Please enter your email.",
    "contact.errEmailInvalid":
      "Please enter a valid email, like name@example.com.",
    "contact.errMessageRequired": "Please write your message.",
    "contact.errMessageShort": "Your message must be at least 10 characters.",
    "contact.whatsappHello": "Hello F!en team,",

    "cta.eyebrow": "GET THE APP",
    "cta.title": "Your Lost Item Might Be Closer Than You Think.",
    "cta.lead":
      "Take the next step with F!en. Browse, post, and reconnect in the mobile app.",

    "footer.tagline":
      "A mobile app that helps lost belongings find their way back to their owners.",
    "footer.explore": "Explore",
    "footer.getApp": "Get the app",
    "footer.contact": "Contact",
    "footer.contactForm": "Contact form",
    "footer.rights": "© 2026 F!en. All rights reserved.",
    "footer.privacy": "Privacy Policy",
    "footer.terms": "Terms & Conditions",

    "pending.title": "Official links will be added before launch.",
    "pending.text":
      "Store downloads, support contact, and legal pages are placeholders for now.",
    "pending.back": "Back to website",
  },

  ar: {
    skip: "انتقل إلى المحتوى",
    menu: "فتح القائمة",

    "nav.home": "الرئيسية",
    "nav.about": "عن F!en",
    "nav.how": "كيف يعمل",
    "nav.features": "المميزات",
    "nav.nearby": "حولك",
    "nav.faq": "الأسئلة الشائعة",
    "nav.download": "حمّل التطبيق",

    "store.getItOn": "احصل عليه من",
    "store.downloadOn": "حمّل من",

    "hero.pill": "تطبيق المفقودات والموجودات",
    "hero.title1": "فقدت شيئاً؟ لنساعده في",
    "hero.title2": "العودة إليك.",
    "hero.lead":
      "يربط F!en بين من فقدوا أغراضهم ومن عثروا عليها، باستخدام مطابقة بالذكاء الاصطناعي تسهّل لمّ الشمل.",
    "hero.note": "ابحث وانشر وتحدّث من خلال التطبيق.",
    "hero.chip": "تطابق محتمل",

    "about.eyebrow": "عن F!EN",
    "about.title": "طريق عودة مشترك.",
    "about.p1":
      "عندما يضيع شيء ما، تتفرق الأوصاف بين مجموعات المحادثة ومنشورات التواصل. يمنح F!en الأغراض المفقودة والموجودة مكاناً واحداً منظماً في تطبيق مخصص.",
    "about.p2":
      "سواء فقدت غرضاً أو وجدت واحداً، يمكنك نشر منشور ومراجعة التطابقات المحتملة بالذكاء الاصطناعي داخل التطبيق.",
    "about.lostTitle": "فقدت شيئاً",
    "about.lostText": "صف ما فُقد ليتعرف عليه من وجده.",
    "about.foundTitle": "وجدت شيئاً",
    "about.foundText": 'أنشئ منشور "موجود" لتساعد المالك على الوصول إليه.',

    "how.eyebrow": "كيف يعمل",
    "how.title": "أربع خطوات للعودة.",
    "how.lead": "من أول منشور حتى تأكيد التسليم. كل شيء يتم داخل التطبيق.",
    "how.s1t": "بلّغ",
    "how.s1p":
      'انشر منشور "مفقود" أو "موجود" في التطبيق. أضف وصفاً مفيداً وموقعاً عاماً.',
    "how.s2t": "اكتشف",
    "how.s2p":
      "تصفّح المنشورات المتاحة. حدّد بحثك حسب الفئة أو التاريخ أو المكان.",
    "how.s3t": "طابِق",
    "how.s3p": "يقترح F!en منشورات مفقودة وموجودة قد تصف الغرض نفسه.",
    "how.s4t": "تواصل",
    "how.s4p": "راسل الطرف الآخر داخل التطبيق وأكّدا التسليم معاً.",

    "features.eyebrow": "المميزات",
    "features.title": "طريقة أفضل للعثور على ما يهمك.",
    "features.lead":
      "أدوات للنشر والبحث والتحقق من التفاصيل وترتيب الإرجاع من هاتفك.",
    "features.f1t": "منشورات المفقودات والموجودات",
    "features.f1p":
      "انشر ما فقدته أو ما وجدته، مع تفاصيل تساعد الآخرين على التعرف عليه.",
    "features.f2t": "مطابقة بالذكاء الاصطناعي",
    "features.f2p":
      "احصل على اقتراحات حسب تفاصيل الغرض والفئة والتاريخ والمكان.",
    "features.f3t": "بحث ذكي وفلاتر",
    "features.f3p": "حدّد النتائج حسب المحافظة والمدينة والفئة والتاريخ.",
    "features.f4t": "تواصل داخل التطبيق",
    "features.f4p": "ناقش التفاصيل ورتّب الإرجاع دون مشاركة رقم هاتفك.",
    "features.f5t": "الإشعارات",
    "features.f5p": "تابع التطابقات المحتملة والرسائل الجديدة وطلبات التسليم.",
    "features.f6t": "تأكيد التسليم",
    "features.f6p":
      "يؤكد الطرفان التسليم قبل اعتبار المنشورات المرتبطة مكتملة.",
    "features.f7t": "فئات منظمة",
    "features.f7p":
      "اعثر على الحقائب والإلكترونيات والمفاتيح وغيرها في فئات واضحة.",
    "features.f8t": "حماية الخصوصية",
    "features.f8p":
      "بيانات التواصل الشخصية تبقى خاصة. وللمستندات الحساسة حماية إضافية.",

    "nearby.eyebrow": "المفقودات والموجودات حولك",
    "nearby.title": "المفقودات والموجودات حولك",
    "nearby.lead": "ابحث عن مدينتك وشاهد عدد البلاغات المنشورة فيها.",
    "nearby.label": "اسم المدينة",
    "nearby.placeholder": "مثال: دمنهور",
    "nearby.search": "بحث",
    "nearby.caption": "البلاغات في المدينة المختارة",
    "nearby.colType": "نوع البلاغ",
    "nearby.colCount": "العدد",
    "nearby.total": "إجمالي البلاغات",
    "nearby.lost": "مفقود",
    "nearby.found": "موجود",
    "nearby.recent": "أحدث البلاغات",
    "nearby.errRequired": "من فضلك اكتب اسم المدينة.",
    "nearby.errShort": "يجب أن يتكون اسم المدينة من حرفين على الأقل.",
    "nearby.loadingCities": "جارٍ البحث عن المدن...",
    "nearby.noCities": "لم نجد مدناً بهذا الاسم. جرّب كتابة مختلفة.",
    "nearby.cityError": "تعذّر البحث عن المدن. تحقق من الاتصال وحاول مرة أخرى.",
    "nearby.chooseCity": "اختر مدينتك من القائمة.",
    "nearby.selected": "المدينة المختارة:",
    "nearby.loadingStats": "جارٍ تحميل البلاغات...",
    "nearby.statsError":
      "تعذّر تحميل البلاغات من F!en حالياً. حاول مرة أخرى لاحقاً.",
    "nearby.notEgypt": "الخدمة تغطي المدن المصرية فقط حالياً.",
    "nearby.noMatch": "لم نتمكن من مطابقة هذه المدينة مع مواقع F!en.",
    "nearby.empty": "لا توجد بلاغات منشورة في هذه المدينة بعد.",

    "preview.eyebrow": "معاينة التطبيق",
    "preview.title": "ألقِ نظرة داخل F!en.",
    "preview.lead":
      "شاهد التطبيق الفعلي، من الصفحة الرئيسية حتى محادثة عن غرض موجود.",
    "preview.in": "داخل التطبيق",
    "preview.p1t": "الرئيسية",
    "preview.p1p": "تعرّف على التطبيق وشاهد أحدث المنشورات.",
    "preview.p2t": "تصفّح",
    "preview.p2p": "ابحث وفلتر المنشورات النشطة.",
    "preview.p3t": "إنشاء منشور",
    "preview.p3p": "اختر هل فقدت غرضاً أم وجدته.",
    "preview.p4t": "المطابقة",
    "preview.p4p": "قارن التفاصيل قبل التواصل.",
    "preview.p5t": "المحادثة",
    "preview.p5p": "ناقش الغرض ونسّق إرجاعه.",
    "preview.p6t": "الملف الشخصي",
    "preview.p6p": "أدر منشوراتك وتفضيلاتك.",

    "privacy.eyebrow": "الخصوصية والثقة",
    "privacy.title": "شارك الغرض، وليس بياناتك الخاصة.",
    "privacy.lead":
      "يساعدك F!en على التواصل مع إبقاء المعلومات الشخصية بعيداً عن الصفحة العامة.",
    "privacy.t1": "بيانات التواصل تبقى خاصة",
    "privacy.p1":
      "استخدم الرسائل داخل التطبيق. بيانات التواصل الشخصية لا تظهر في المنشورات العامة.",
    "privacy.t2": "عناية إضافية بالمستندات",
    "privacy.p2":
      "الفئات الحساسة لا تسمح برفع الصور. لا تشارك رقم هويتك أبداً.",
    "privacy.t3": "اقتراحات وليست إثباتاً",
    "privacy.p3":
      "التطابق بالذكاء الاصطناعي نقطة بداية. تحقق من التفاصيل المميزة قبل تسليم أي شيء.",
    "privacy.t4": "أبلغ عن مخاوفك",
    "privacy.p4": "أبلغ عن منشور أو حساب غير لائق للمراجعة مباشرة من التطبيق.",

    "faq.eyebrow": "الأسئلة الشائعة",
    "faq.title": "معلومات مفيدة.",
    "faq.lead": "إجابات عن العثور على الأغراض والتواصل وما يجب إبقاؤه خاصاً.",
    "faq.q1": "ما هو F!en؟",
    "faq.a1":
      "F!en تطبيق للمفقودات والموجودات. يساعد من فقدوا أغراضهم على التواصل مع من عثروا عليها.",
    "faq.q2": "كيف تعمل المطابقة بالذكاء الاصطناعي؟",
    "faq.a2":
      "يقارن F!en تفاصيل الغرض والفئة والتاريخ والمكان ليقترح منشورات مفقودة وموجودة قد تصف الغرض نفسه. الاقتراح نقطة بداية وليس إثباتاً.",
    "faq.q3": "هل F!en مجاني؟",
    "faq.a3":
      "ستتوفر معلومات الأسعار الرسمية في صفحات المتاجر عند إطلاق التطبيق.",
    "faq.q4": "كيف أبلّغ عن غرض مفقود؟",
    "faq.a4":
      'افتح التطبيق، اضغط على زر + واختر "فقدت غرضاً". أضف وصفاً وفئة وتاريخاً وموقعاً عاماً، ثم انشر المنشور.',
    "faq.q5": "هل أستطيع الإبلاغ عن غرض وجدته؟",
    "faq.a5": 'نعم. أنشئ منشور "موجود" ليتعرف المالك على الغرض ويتواصل معك.',
    "faq.q6": "كيف أتواصل مع مستخدم آخر؟",
    "faq.a6":
      "استخدم الرسائل داخل التطبيق. يمكنك مناقشة الغرض وترتيب الإرجاع دون مشاركة رقم هاتفك.",
    "faq.q7": "كيف أؤكد التسليم؟",
    "faq.a7":
      "يؤكد الطرفان التسليم داخل التطبيق. بعد ذلك تُعتبر المنشورات المرتبطة مكتملة.",
    "faq.q8": "هل يستطيع الجميع رؤية بياناتي الشخصية؟",
    "faq.a8":
      "لا. بيانات التواصل الخاصة بك تبقى خاصة ولا تظهر في المنشورات العامة.",

    "contact.eyebrow": "تواصل معنا",
    "contact.title": "عندك سؤال؟",
    "contact.lead": "أرسل لنا رسالة. سيفتح واتساب ومعه نصك جاهز للإرسال.",
    "contact.name": "الاسم",
    "contact.email": "البريد الإلكتروني",
    "contact.message": "الرسالة",
    "contact.send": "أرسل عبر واتساب",
    "contact.errNameRequired": "من فضلك أدخل اسمك.",
    "contact.errNameShort": "يجب أن يتكون الاسم من حرفين على الأقل.",
    "contact.errEmailRequired": "من فضلك أدخل بريدك الإلكتروني.",
    "contact.errEmailInvalid":
      "من فضلك أدخل بريداً صحيحاً، مثل name@example.com.",
    "contact.errMessageRequired": "من فضلك اكتب رسالتك.",
    "contact.errMessageShort": "يجب أن تتكون الرسالة من 10 أحرف على الأقل.",
    "contact.whatsappHello": "مرحباً فريق F!en،",

    "cta.eyebrow": "حمّل التطبيق",
    "cta.title": "غرضك المفقود قد يكون أقرب مما تتخيل.",
    "cta.lead":
      "اتخذ الخطوة التالية مع F!en. تصفّح وانشر وتواصل من خلال التطبيق.",

    "footer.tagline": "تطبيق يساعد الأغراض المفقودة على العودة إلى أصحابها.",
    "footer.explore": "استكشف",
    "footer.getApp": "حمّل التطبيق",
    "footer.contact": "تواصل",
    "footer.contactForm": "نموذج التواصل",
    "footer.rights": "© 2026 F!en. جميع الحقوق محفوظة.",
    "footer.privacy": "سياسة الخصوصية",
    "footer.terms": "الشروط والأحكام",

    "pending.title": "سيتم إضافة الروابط الرسمية قبل الإطلاق.",
    "pending.text":
      "روابط المتاجر وبيانات الدعم والصفحات القانونية مؤقتة حالياً.",
    "pending.back": "العودة إلى الموقع",
  },
};

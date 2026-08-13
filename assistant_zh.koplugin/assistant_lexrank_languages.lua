-- Language-specific modules for LexRank
-- This module provides language detection and language-specific processing

local LexRankLanguages = {}

-- Build language code mapping once at module initialization (cached for performance)
local language_mappings = {
    en = { "english", "en", "en_us", "en_gb", "en-us", "en-gb" },
    es = { "spanish", "español", "es", "es_es", "es_mx", "es_ar", "es_co", "es-es", "es-mx" },
    fr = { "french", "français", "francais", "fr", "fr_fr", "fr_ca", "fr_be", "fr_ch", "fr-fr", "fr-ca" },
    de = { "german", "deutsch", "de", "de_de", "de_at", "de_ch", "de-de", "de-at" },
    tr = { "turkish", "türkçe", "turkce", "tr", "tr_tr", "tr-tr" },
    zh = { "chinese", "chinese (simplified)", "chinese (traditional)", "中文", "简体中文", "繁體中文",
           "zh", "zh_cn", "zh_tw", "zh_hk", "zh_hans", "zh_hant", "zh-cn", "zh-tw", "zh-hk",
           "zh-hans", "zh-hant", "zh-hans-cn", "zh-hant-tw" },
}

-- Build the lookup table once at initialization
local language_map_cache = {}
for base_lang, variants in pairs(language_mappings) do
    for _, variant in ipairs(variants) do
        language_map_cache[variant] = base_lang
    end
end

-- Language code mapping and normalization (uses cached mapping)
local function normalize_language_code(lang_code)
    if not lang_code then
        return "en"
    end

    -- Convert to lowercase and lookup in cached table (O(1) instead of rebuilding)
    local normalized = lang_code:lower()
    return language_map_cache[normalized] or "en"  -- Default to English
end

-- Base language module template (for documentation/reference)
-- local BaseLanguage = {
--     stop_words = {},
--     sentence_delimiters = {".", "!", "?", ";"},
--     min_sentence_length = 10,
--     min_word_length = 2
-- }

-- English language module
local EnglishLanguage = {
    stop_words = {
        "a", "an", "and", "are", "as", "at", "be", "by", "for", "from", "has", "he",
        "in", "is", "it", "its", "of", "on", "that", "the", "to", "was", "were", "will",
        "with", "would", "i", "you", "your", "we", "they", "them", "this", "these", "those",
        "have", "had", "do", "does", "did", "can", "could", "should", "may", "might",
        "must", "shall", "am", "been", "being", "into", "through", "during", "before",
        "after", "above", "below", "up", "down", "out", "off", "over", "under", "again",
        "further", "then", "once", "here", "there", "when", "where", "why", "how", "all",
        "any", "both", "each", "few", "more", "most", "other", "some", "such", "no",
        "nor", "not", "only", "own", "same", "so", "than", "too", "very", "just", "now"
    },
    sentence_delimiters = { ".", "!", "?", ";" },
    min_sentence_length = 10,
    min_word_length = 2,
    entity_pattern = "^[A-Z]",  -- Detect proper nouns starting with uppercase

    -- Simple stemming patterns for English
    stemming_patterns = {
        { pattern = "ing$", replacement = "" },
        { pattern = "ed$", replacement = "" },
        { pattern = "es$", replacement = "" },
        { pattern = "s$", replacement = "" },
        { pattern = "ly$", replacement = "" },
        { pattern = "er$", replacement = "" },
        { pattern = "est$", replacement = "" }
    },

    tokenize_words = function(self, sentence)
        if not sentence then return {} end
        local words = {}
        for word in sentence:gmatch("%w+") do
            local clean_word = word:lower()
            if #clean_word >= self.min_word_length and not self.stop_words_set[clean_word] then
                table.insert(words, clean_word)
            end
        end
        return words
    end
}

-- Spanish language module
local SpanishLanguage = {
    stop_words = {
        "el", "la", "de", "que", "y", "a", "en", "un", "ser", "se", "no", "te", "lo", "le",
        "da", "su", "por", "son", "con", "para", "al", "una", "era", "dos", "pero", "todo",
        "era", "muy", "son", "fue", "han", "más", "bien", "ver", "sin", "año", "día", "vez",
        "otro", "como", "cada", "años", "este", "esta", "estos", "estas", "del", "las", "los",
        "uno", "donde", "cuando", "quien", "porque", "antes", "después", "desde", "hasta"
    },
    sentence_delimiters = { ".", "!", "?", ";" },
    min_sentence_length = 10,
    min_word_length = 2,
    entity_pattern = "^[A-ZÁÉÍÓÚÑ]",  -- Detect proper nouns starting with uppercase (including accented chars)

    -- Simple stemming patterns for Spanish
    stemming_patterns = {
        { pattern = "ando$", replacement = "" },   -- gerund -ando
        { pattern = "iendo$", replacement = "" },  -- gerund -iendo
        { pattern = "ado$", replacement = "" },    -- past participle -ado
        { pattern = "ida$", replacement = "" },    -- past participle -ida
        { pattern = "mente$", replacement = "" },  -- adverb -mente
        { pattern = "ción$", replacement = "" },   -- noun -ción
        { pattern = "sión$", replacement = "" },   -- noun -sión
        { pattern = "os$", replacement = "" },     -- plural masculine
        { pattern = "as$", replacement = "" },     -- plural feminine
        { pattern = "es$", replacement = "" },     -- plural
        { pattern = "s$", replacement = "" }       -- plural
    },

    tokenize_words = function(self, sentence)
        if not sentence then return {} end
        local words = {}
        for word in sentence:gmatch("[%w%%ññáéíóúüñ]+") do
            local clean_word = word:lower()
            if #clean_word >= self.min_word_length and not self.stop_words_set[clean_word] then
                table.insert(words, clean_word)
            end
        end
        return words
    end
}

-- French language module
local FrenchLanguage = {
    stop_words = {
        "le", "de", "et", "à", "un", "il", "être", "en", "avoir", "que", "pour",
        "dans", "ce", "son", "une", "sur", "avec", "ne", "se", "pas", "tout", "plus",
        "par", "grand", "ou", "où", "mais", "si", "des", "du", "au", "aux", "la", "les",
        "ces", "cette", "celui", "celle", "ceux", "celles", "qui", "quoi", "dont",
        "donc", "alors", "comme", "sans", "sous", "entre", "pendant", "après", "avant"
    },
    sentence_delimiters = { ".", "!", "?", ";" },
    min_sentence_length = 10,
    min_word_length = 2,
    entity_pattern = "^[A-ZÀÂÄÉÈÊËÏÎÔÖÙÛÜÇ]",  -- Detect proper nouns starting with uppercase (including accented/special chars)

    -- Simple stemming patterns for French
    stemming_patterns = {
        { pattern = "ment$", replacement = "" },   -- adverb -ment
        { pattern = "ation$", replacement = "" },  -- noun -ation
        { pattern = "tion$", replacement = "" },   -- noun -tion
        { pattern = "sion$", replacement = "" },   -- noun -sion
        { pattern = "eur$", replacement = "" },    -- agent noun -eur
        { pattern = "euse$", replacement = "" },   -- agent noun -euse
        { pattern = "ant$", replacement = "" },    -- present participle -ant
        { pattern = "ent$", replacement = "" },    -- present participle -ent
        { pattern = "és$", replacement = "" },     -- past participle plural
        { pattern = "ées$", replacement = "" },    -- past participle feminine plural
        { pattern = "é$", replacement = "" },      -- past participle
        { pattern = "ée$", replacement = "" },     -- past participle feminine
        { pattern = "s$", replacement = "" }       -- plural
    },

    tokenize_words = function(self, sentence)
        if not sentence then return {} end
        local words = {}
        for word in sentence:gmatch("[%w%%àâäéèêëïîôöùûüÿçñ]+") do
            local clean_word = word:lower()
            if #clean_word >= self.min_word_length and not self.stop_words_set[clean_word] then
                table.insert(words, clean_word)
            end
        end
        return words
    end
}

-- German language module
local GermanLanguage = {
    stop_words = {
        "der", "die", "und", "in", "den", "von", "zu", "das", "mit", "sich", "des", "auf",
        "für", "ist", "im", "dem", "nicht", "ein", "eine", "als", "auch", "es", "an", "werden",
        "aus", "er", "hat", "dass", "sie", "nach", "wird", "bei", "einer", "um", "am", "sind",
        "noch", "wie", "einem", "über", "einen", "so", "zum", "war", "haben", "nur", "oder",
        "aber", "vor", "zur", "bis", "mehr", "durch", "man", "sein", "wurde", "sei", "ich",
        "du", "wir", "ihr", "mich", "mir", "uns", "euch", "sich", "ihm", "ihn", "ihr", "ihnen"
    },
    sentence_delimiters = { ".", "!", "?", ";" },
    min_sentence_length = 10,
    min_word_length = 2,
    entity_pattern = "^[A-ZÄÖÜ]",  -- Detect proper nouns starting with uppercase (including umlauts)

    -- Simple stemming patterns for German
    stemming_patterns = {
        { pattern = "ung$", replacement = "" },    -- noun -ung
        { pattern = "heit$", replacement = "" },   -- noun -heit
        { pattern = "keit$", replacement = "" },   -- noun -keit
        { pattern = "lich$", replacement = "" },   -- adjective/adverb -lich
        { pattern = "isch$", replacement = "" },   -- adjective -isch
        { pattern = "end$", replacement = "" },    -- present participle -end
        { pattern = "ern$", replacement = "" },    -- verb -ern
        { pattern = "en$", replacement = "" },     -- verb infinitive/plural -en
        { pattern = "er$", replacement = "" },     -- comparative/agent -er
        { pattern = "st$", replacement = "" },     -- superlative/2nd person -st
        { pattern = "te$", replacement = "" },     -- past tense -te
        { pattern = "s$", replacement = "" }       -- genitive/plural -s
    },

    tokenize_words = function(self, sentence)
        if not sentence then return {} end
        local words = {}
        for word in sentence:gmatch("[%w%%äöüÄÖÜß]+") do
            local clean_word = word:lower()
            if #clean_word >= self.min_word_length and not self.stop_words_set[clean_word] then
                table.insert(words, clean_word)
            end
        end
        return words
    end
}

-- Turkish language module
local TurkishLanguage = {
    stop_words = {
        "acaba", "acep", "acıkça", "acıkçası", "adeta", "ama", "amma", "anca", "ancak", "aslında",
        "az", "bana", "bazen", "bazı", "belki", "ben", "beni", "beriki", "bile", "biri",
        "birileri", "birisi", "birkaç", "birşey", "biz", "bizim", "bizimki", "bu", "buna", "bunda",
        "bundan", "bunlar", "bunu", "bunun", "burası", "cümlesi", "çünkü", "çoğu", "çok", "da",
        "daha", "dahi", "de", "defa", "değil", "denli", "diye", "düşünce", "eğer", "elbette",
        "en", "fakat", "gerek", "gibi", "gibisinden", "hem", "hep", "hepsi", "her", "hiç",
        "için", "ile", "ilen", "ise", "işte", "kadar", "kah", "kez", "ki", "kim", "kimi",
        "kimisi", "kimse", "lakin", "madem", "mademki", "mamafih", "meğer", "meğerse", "mu", "mü",
        "nasıl", "neden", "nedeniyle", "nerde", "nerede", "nereye", "niçin", "niye", "o", "onca",
        "ona", "onda", "ondan", "onlar", "onu", "onun", "oysa", "oysaki", "pek", "peki",
        "rağmen", "sadece", "sanki", "sen", "siz", "sonra", "şayet", "şey", "şöyle", "şu",
        "tam", "tüm", "ve", "veya", "veyahut", "ya", "yani", "yok", "yoksa", "zaten", "zira"
    },
    sentence_delimiters = { ".", "!", "?", ";" },
    min_sentence_length = 10,
    min_word_length = 2,
    entity_pattern = "^[A-ZÇĞİÖŞÜÇĞİÖŞÜ]",  -- Detect proper nouns starting with uppercase (including Turkish special chars)

    tokenize_words = function(self, sentence)
        if not sentence then
            return {}
        end
        local words = {}
        for word in sentence:gmatch("[%w%%çğıöşüÇĞİÖŞÜ]+") do
            local clean_word = word:lower()
            if #clean_word >= self.min_word_length and not self.stop_words_set[clean_word] then
                table.insert(words, clean_word)
            end
        end
        return words
    end
}

-- Chinese language module (简体中文)
local ChineseLanguage = {
    stop_words = {
        -- 单字虚词/高频词
        "的", "了", "是", "在", "我", "有", "和", "就", "不", "人", "都", "一", "上", "也",
        "很", "到", "说", "要", "去", "你", "会", "着", "没", "看", "好", "自", "己", "这",
        "那", "他", "她", "它", "们", "吗", "呢", "啊", "吧", "得", "地", "与", "或", "及",
        "而", "但", "并", "又", "还", "再", "才", "只", "被", "把", "让", "给", "向", "从",
        "对", "于", "以", "为", "等", "过", "来", "里", "中", "前", "后", "之", "其", "此",
        "各", "每", "些", "么", "样", "怎", "哪", "谁", "几", "多", "少", "什", "能", "可",
        "当", "因", "所", "如", "若", "则", "虽", "然", "已", "曾", "将", "正", "最", "太",
        "更", "越", "非", "无", "未", "别", "再", "很", "挺", "蛮", "真", "挺",
        -- 常见双字虚词/代词
        "我们", "你们", "他们", "她们", "它们", "自己", "一个", "一些", "这个", "那个",
        "这些", "那些", "什么", "怎么", "怎样", "为什么", "如何", "哪里", "那儿", "这儿",
        "现在", "已经", "正在", "将要", "没有", "不是", "可以", "能够", "应该", "必须",
        "因为", "所以", "但是", "然而", "而且", "并且", "或者", "虽然", "如果", "那么",
        "然后", "于是", "不过", "只是", "就是", "还是", "还有", "以及", "对于", "关于",
        "通过", "经过", "根据", "按照", "为了", "由于", "随着", "其中", "之间", "之后",
        "之前", "以后", "以前", "时候", "东西", "事情", "地方", "里面", "外面", "上面",
        "下面", "面前", "背后", "旁边", "周围", "附近", "这里", "那里", "大家", "人家",
        "别人", "其他", "别的", "一切", "所有", "全部", "整个", "每个", "任何", "某些",
        "另外", "此外", "同时", "一起", "一样", "一般", "一直", "总是", "经常", "有时",
        "偶尔", "突然", "立刻", "马上", "终于", "最后", "最初", "开始", "结束", "继续",
    },
    sentence_delimiters = { "。", "！", "？", "；", ".", "!", "?", ";" },
    min_sentence_length = 6,
    min_word_length = 1,
    -- 中文没有大小写专名启发式，entity_pattern 留空（回退到不提取专名）

    -- 中文没有词形变化，无需词干化
    stemming_patterns = nil,

    tokenize_words = function(self, sentence)
        if not sentence then return {} end
        local words = {}
        -- 提取连续的中文字符（UTF-8 三字节 CJK 基本区）
        local chars = {}
        for ch in sentence:gmatch("[\228-\233][\128-\191][\128-\191]") do
            table.insert(chars, ch)
        end
        -- 使用二元组（bigram）滑动窗口分词：无需分词库即可兼顾匹配精度，
        -- 例："哈利波特" → "哈利"、"利波"、"波特"
        for i = 1, #chars do
            if i < #chars then
                local bigram = chars[i] .. chars[i + 1]
                if not self.stop_words_set[bigram] then
                    table.insert(words, bigram)
                end
            elseif #chars == 1 then
                -- 单个汉字：仅当不是停用词时保留
                if not self.stop_words_set[chars[i]] then
                    table.insert(words, chars[i])
                end
            end
        end
        -- 中英混排时保留 ASCII 单词
        for word in sentence:gmatch("%w+") do
            local clean_word = word:lower()
            if #clean_word >= 2 and not self.stop_words_set[clean_word] then
                table.insert(words, clean_word)
            end
        end
        return words
    end,
}

-- Convert stop words arrays to hash sets for O(1) lookup
local function prepare_language_module(module)
    if not module.stop_words_set then
        module.stop_words_set = {}
        for _, word in ipairs(module.stop_words) do
            module.stop_words_set[word] = true
        end
    end
    return module
end

-- Registry of available languages
local language_registry = {
    ["en"] = EnglishLanguage,
    ["es"] = SpanishLanguage,
    ["fr"] = FrenchLanguage,
    ["de"] = GermanLanguage,
    ["tr"] = TurkishLanguage,
    ["zh"] = ChineseLanguage
}

-- Apply stemming patterns to a word for fuzzy matching
function LexRankLanguages.stem_word(word, language_code)
    local language_module = LexRankLanguages.get_language_module(language_code)

    if not language_module.stemming_patterns then
        return word -- No stemming patterns available
    end

    local stemmed_word = word:lower()

    -- Apply stemming patterns in order (longest first for better results)
    for _, pattern_info in ipairs(language_module.stemming_patterns) do
        local new_word = stemmed_word:gsub(pattern_info.pattern, pattern_info.replacement)
        if new_word ~= stemmed_word and #new_word >= 3 then -- Ensure minimum root length
            stemmed_word = new_word
            break -- Apply only the first matching pattern
        end
    end

    return stemmed_word
end

-- Get language module for a given language code
function LexRankLanguages.get_language_module(language_code)
    local normalized_code = normalize_language_code(language_code)
    local module = language_registry[normalized_code]

    if not module then
        -- Fallback to English if language not supported
        module = language_registry["en"]
    end

    return prepare_language_module(module)
end

-- Get list of supported languages
function LexRankLanguages.get_supported_languages()
    local supported = {}
    for code, _ in pairs(language_registry) do
        table.insert(supported, code)
    end
    return supported
end

-- Add a new language module (for contributors)
function LexRankLanguages.register_language(language_code, language_module)
    local normalized_code = normalize_language_code(language_code)
    language_registry[normalized_code] = language_module
end

return LexRankLanguages
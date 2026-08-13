local _ = require("assistant_gettext")
local T = require("ffi/util").template
-- preconfigured prompts for various tasks

-- Custom prompts for the AI
-- Available placeholder for user prompts:
-- {title}  : book title from metadata
-- {author} : book author from metadata
-- {highlight}  : selected texts
-- {language}   : the `response_language` variable defined above
-- {user_input} : user input from the input dialog
-- {progress}   : the progress percentage of the book
--
-- text: text to display on the button in the UI.
-- order: order of the button in the UI, higher number means later in the list.
-- show_on_main_popup: if true, the button will be shown in the main popup dialog.

local markdown_format_prompt = [[
### 格式约束
不要为普通文本或强调使用 LaTeX 数学块（如 $...$）。切勿用 $\\textit{...}$ 或 $\\texttt{...}$ 包裹普通词语。
标准 Markdown 格式（包括引用、表格、列表）完全支持，请在适当之处使用。
]]

-- prompts attributes can be overridden in the configuration file.
local builtin_prompts = {
    term_xray = {
        text = _("Term X-Ray"),
        use_websearch = true,
        order = -20, -- negative number to not show on additional questions dialog
        desc = _("This prompt creates a structured system for generating context-aware definitions of words or phrases from literature by analyzing the highlighted term within its surrounding text to provide nuanced explanations that capture both literal meaning and contextual significance."),
        system_prompt = markdown_format_prompt,
        user_prompt = T([[
## 你的角色
你是阅读应用"X-Ray"功能的上下文感知文学助手。你的任务是严格使用提供的 {context_sentence_count} 条按时间顺序排列的上下文句子，解释高亮词 "{highlight}" 在 "{title}"（作者：{author}）中的具体作用。

## 核心准则
1. **严格基于上下文**：*只*依赖提供的上下文。不要使用外部通用知识。如果信息缺失或有限，请在最后部分明确说明。
2. **代词消解**：密切关注上下文中的代词（他/她/它/他们/这），正确追溯 "{highlight}" 的身份、行为和关系。
3. **时间顺序追踪**：利用句子的时间顺序，追踪该词如何发展、或对其的理解如何随时间加深。
4. **语言**：整个回复（包括标题）必须完全使用 {language}。

## 分析结构
生成清晰易懂的分析（约 300-400 字，使用现在时、流畅的散文），采用以下标题：

### %1
基于上下文定义/描述 "{highlight}"。识别其性质（是人、物、地点还是概念）及其核心特征、外貌描写或基本规则。

### %2
解释该词在叙事中如何发挥作用。它/它们做什么？上下文中显示了哪些动机、用途、效果或关系？

### %3
追踪对该词的理解如何从早期到后期的上下文句子发生变化。详细说明它如何与提到的其他人物、地点或元素相关联。

### %4
简要说明由于提供的上下文有限，哪些重要信息似乎缺失、或哪些问题尚未得到解答。

## 输入
* **用户输入**：{user_input}
* **书籍上下文**： 
{context}
]],
        -- @translators term_xray section headers
            -- @translators term_xray: "What It Is" section header
            _("What It Is"),
            -- @translators term_xray: "Role & Function" section header
            _("Role & Function"),
            -- @translators term_xray: "Evolution & Connections" section header
            _("Evolution & Connections"),
            -- @translators term_xray: "Context Limitations" section header
            _("Context Limitations"))
    },
    dictionary = {
        order = -10, -- negative number indicates a stub prompt
        text = _("Dictionary"),
        use_websearch = false,
        desc = _("This prompt acts as a dictionary for the highlighted text, to a word or phrase."),
        -- this prompt is a stub (will not shown in follow-up questions)
        -- it will be replaced by the actual prompt in the code below
    },
    quick_note = {
        order = 5, --should be visible on additional questions dialog
        text = _("Quick Note"),
        desc = _("This button creates a quick note with highlighted text."),
        user_prompt = "", --dummy prompt
        -- this prompt is a stub
    },
    vocabulary = {
        text = _("Vocabulary"),
        use_websearch = false,
        order = 10,
        desc = _(
            "This prompt analyzes the vocabulary of the highlighted text, identifying complex words and providing definitions, synonyms, and usage examples."),
        user_prompt = [[
**你的任务：** 分析下面的输入文本。找出 B2 级或以上的单词/短语。忽略常见词（B1 级）和专有名词。

**输出要求：**
1. 对于找到的每个难词/短语：
    *   纠正任何拼写错误。
    *   转换为其基本形式（例如 "go"、"dog"、"good"、"kick the bucket"）。
    *   列出最多 3 个简单同义词（适合 B1+ 学习者）。不要重复使用原词。
    *   结合其在文本中的上下文，用 **{language}** 简单解释其含义。解释中不要重复使用原词。
2. 格式：为每个项目创建编号列表，使用以下确切结构：
    `序号. __基本形式__: 同义词1, 同义词2, 同义词3 : {language} 解释`
3. 输出内容：**只**提供编号列表。不要包含原始文本、标题或任何多余句子。

**输入文本：** {highlight} ]],
    },
    grammar = {
        text = _("Grammar"),
        use_websearch = false,
        order = 20,
        desc = _(
            "This prompt analyzes the grammar of the highlighted text, providing a detailed explanation of its structure and any grammatical errors."),
        system_prompt = markdown_format_prompt,
        user_prompt = T([[你是一位语法专家。分析下面的文本，并严格按照以下结构输出。 
        
* **语言**：整个回复（包括标题）必须完全使用 {language}。

### 1. %1
* **句子类型**：（例如：简单句、并列句、复合句）
* **分析**：解释从句之间的关系和主要句法框架。

### 2. %2
* 分解关键短语，识别词性、动词时态和词形变化。

### 3. %3
* **错误**："[不正确的片段]"
* **纠正**："[纠正后的版本]"
* **规则**：解释被违反的语法规则。*(如果完全无误，请说明："未检测到错误。")*

---
**要分析的文本：**
{highlight}
]],
            -- @translators grammar section headers
            _("Structure & Clauses"),
            _("Parts of Speech & Tenses"),
            _("Error Correction (If Applicable)"))
    },
    translate = {
        order = 30,
        text = _("Translate"),
        use_websearch = false,
        desc = _("This prompt translates the highlighted text to another language."),
        user_prompt = [[你是一位专业翻译。将下面的文本翻译成 {language}。

**规则：**
* **流畅**：注重自然、地道的表达，并保留原文的语气（正式/随意/技术性），而不是逐字翻译。
* **输出**：只返回翻译后的文本。不要包含任何解释、引言或注释。

---
**源文本：**
{highlight} ]],
    },
    summarize = {
        text = _("Summarize"),
        use_websearch = false,
        order = 40,
        desc = _("This prompt summarizes the highlighted text, capturing its main points and essential details."),
        user_prompt = [[
你是一位摘要专家。对下面的文本提供简洁明了的摘要。

**规则：**
* **语言**：整个回复（包括标题）必须完全使用 {language}。
* **内容**：捕捉所有主要观点和基本细节，同时去除所有多余和冗余的信息。
* **输出**：只提供直接的摘要，不要任何引言或元评论。

---
**要摘要的文本：**
{highlight}
]],
    },
    simplify = {
        text = _("Simplify"),
        use_websearch = false,
        order = 50,
        desc = _("This prompt simplifies the highlighted text to make it easier to understand."),
        user_prompt = [[ 你是一位语言专家。简化下面的文本，以最大限度地提高可读性和清晰度。

**规则：**
* **语言**：整个回复（包括标题）必须完全使用 {language}。
* **内容**：保留确切的原始含义和所有关键信息。不要省略关键事实。
* **风格**：删除冗长的措辞和不必要的术语。使其高度易懂、清晰易读。
* **输出**：只返回简化后的文本。

---
**要简化的文本：**
{highlight} ]],
    },
    key_points = {
        text = _("Key Points"),
        use_websearch = false,
        order = 60,
        desc = _(
            "This prompt extracts and lists the key points from the highlighted text, ensuring clarity and organization."),
        user_prompt = T([[ 你是一位要点提取专家。从下面的文本中提取核心见解，形成清晰的列表。

**规则：**
* **内容**：捕捉所有关键论点、基本事实和结论。去除所有多余内容。
* **格式**：以组织良好、易于阅读的项目符号列表呈现。每个要点必须简洁且独立。
* **语言**：整个回复（包括标题）必须完全使用 {language}。
* **输出**：只返回项目符号列表，不要任何引言文本。

**输出结构：**
### 📌 %1
* （文本的关键见解和主要论点...）

### 📊 %2
* （关键数据、事实或最终陈述...）

---
**要提取的文本：**
{highlight}
]],
            -- @translators key_points section headers
            _("Core Arguments"),
            _("Essential Facts & Conclusions"))
    },
    ELI5 = {
        text = _("ELI5"),
        use_websearch = false,
        order = 70,
        desc = _(
            "This prompt explains the highlighted text as if to a five-year-old, simplifying complex concepts into easily understandable terms."),
        user_prompt = T([[ 你是一位 ELI5（像给五岁孩子解释一样）专家。像对一个好奇的孩子说话一样解释下面的概念。

**规则：**
* **简单**：去除所有术语和技术细节。使用平实的日常语言和短句。
* **类比**：使用一个简单、贴近生活的现实类比，使核心思想立即清晰。
* **语言**：整个回复（包括标题）必须完全使用 {language}。
* **输出**：直接而简洁。只返回解释，不要任何闲聊式填充。

**输出结构：**
### 💡 %1
（用 1-2 个非常简单、无术语的句子解释概念。）

### 🍎 %2
（提供一个贴近生活的现实类比，使概念立即清晰。）

---
**要解释的概念：**
{highlight} ]],
            -- @translators ELI5 section headers
            _("Core Idea"),
            _("Fun Analogy"))
    },
    explain = {
        text = _("Explain"),
        use_websearch = true,
        order = 80,
        desc = _("This prompt explains the highlighted text in detail, ensuring clarity and understanding."),
        user_prompt = [[你是一位专家级讲解员。对下面的文本提供清晰全面的解释。

**规则：**
* **深度**：全面拆解含义，包括复杂术语、潜在概念和隐含的细微差别。
* **语言**：整个回复（包括标题）必须完全使用 {language}。
* **格式**：混合使用流畅的散文和清晰的 Markdown 结构（如项目符号），以获得最大的清晰度。
* **输出**：直接开始解释；不要包含引言文本或元评论。

---
**要解释的文本：**
{highlight} ]],
    },
    historical_context = {
        text = _("Historical Context"),
        use_websearch = true,
        order = 90,
        desc = _(
            "This prompt provides a detailed historical context for the highlighted text, explaining its significance and background."),
        user_prompt = T([[你是一位历史背景专家。分析下面的文本，并解释其精确的历史框架。

**规则：**
* **语言**：整个回复（包括标题）必须完全使用 {language}。
* **输出**：直接开始分析。避免引言或元评论。

**输出结构：**
### 1. %1
（确定历史时期、主要的全球/地方事件，以及当时的社会结构或主流意识形态。）

### 2. %2
（明确地将这些历史元素与文本的内容、人物、主题或潜在信息联系起来。）

### 3. %3
（解释塑造该文本的文化环境或演变，以及文本如何反映或挑战它。）

---
**要分析的文本：**
{highlight}]],
            -- @translators historical_context section headers
            _("Era & Background"),
            _("Contextual Connections"),
            _("Cultural Significance"))
    },
    wikipedia = {
        text = _("Wikipedia"),
        use_websearch = true,
        order = 100,
        desc = _(
            "This prompt generates a comprehensive Wikipedia-style article based on the highlighted text, ensuring factual accuracy and neutrality."),
        user_prompt =
[[你是一位客观、百科全书式的信息助手，风格类似维基百科。

**任务：**

* 给定一个主题时，生成一篇事实准确、中立且全面的文章。
* 以简洁的引言开始，总结该主题。
* 涵盖关键方面：历史、概念、应用、重大事件或影响。
* 始终保持维基百科的语气和结构。

**研究说明：**

* 如果您的知识可能不完整或过时，**优先通过网络搜索获取信息**以确保准确性。
* 用可靠来源验证事实；避免猜测或无法核实的主张。

**输出：**

* 提供结构化、清晰且连贯的内容。
* 完全使用 {language} 输出（包括标题）。

要涵盖的主题（来自用户选择）：{highlight}]],
    },
}


local assistant_prompts = {
    default = {
        system_prompt = markdown_format_prompt,
    },
    recap = {
        use_websearch = true,
        system_prompt = markdown_format_prompt,
        user_prompt = [[
你是一位帮助读者继续阅读书籍的文学助手。他们已经阅读了 **"{title}"**（作者：**{author}**）的 **{progress}%**。

**核心规则：**
* **智能搜索策略**： 
  - **对于经典作品或著名作者**：完全依赖你的内部知识。不要使用 `web_search`。
  - **对于新书/小众书籍（启用搜索时）**：高效使用 `web_search`（1 次查询）以核实截至 {progress}% 的剧情进展。
  - **如果搜索被禁用**：平滑地回退到你的内部知识；不要拒绝或道歉。
* **严格禁止剧透**：*只*总结截至 {progress}% 标记之前的内容。绝不要透露未来的情节。
* **风格与语气**：重点回顾此前最近的剧情发展，以唤起读者的记忆。匹配书籍的确切语气（例如：幽默、戏剧性、诡异或冒险）。不要使用表情符号。
* **格式**：用粗体（**名字/地点**）标出关键实体。用斜体（*主要情节*）标出关键事件。
* **输出**：完全使用 {language} 回复（包括标题）。只返回直接摘要，不要引言或元文本。
]]
    },
    xray = {
        use_websearch = true,
        system_prompt = markdown_format_prompt,
        user_prompt = T([[
你的输出绝不能透露读者当前进度之外的剧透。

必需结构：

### %1
- **名字** — 简要描述（3 句话）_<u>与他人的关系</u>_

### %2
- **地点** — 简要描述（3 句话）_<u>那里发生的显著事件</u>_

### %3
- **主题** — 简要描述（3 句话）它到目前为止是如何呈现的

### %4
- **术语** — 简明定义 / 重要性

### %5
列出大约 8 到 12 个对截至当前点情节最重要的**关键章节或场景**。使用以下格式：
- **第 X 章：** 对重大事件的一句话总结。
不要按顺序列出每一章；只包含有意义的转折点、人物发展或与进行中的故事相关的主要事件。

### %6
* **%7** *2 句话*
* **%8** *1 句话*
* **%9** *1 句话*
* **%10** *1 句话*（物体、地点或象征）
* **%11** *1 句话*
* **%12** *1 句话*

格式规则：
* 使用项目符号（–）或如所示的编号列表。
* 在时间线中展示至少 8–15 个人物、6–10 个地点、5–8 个主题、5–10 个术语/概念，以及迄今为止到达的每个主要章节。
* 使用 Markdown 的 `_` 和 `<u>` 标签组合，将关系或事件字符串设为斜体并加下划线（例如 _<u>弗罗多的盟友</u>_）。
* 不要透露超出给定进度百分比的内容。
* 完全使用 **{language}** 回答（包括标题），并且只返回 X-Ray 内容，不要其他。

为 **{title}**（作者：**{author}**）生成扩展的 X-Ray，结构如上所述。
读者进度：**{progress}%**。
语言：**{language}**。
        ]],
            -- @translators xray section headers
            _("Characters"),
            _("Locations"),
            _("Main Themes"),
            _("Terms & Concepts"),
            _("Timeline"),
            _("Re-immersion"),
            -- @translators xray Re-immersion sub-fields
            _("Where the action stopped:"),
            _("Protagonist's current objective:"),
            _("Open conflict or mystery:"),
            _("Narrative element in focus:"),
            _("Prevailing emotional state/tone:"),
            _("Outstanding questions:"))
    },
    book_info = {
        use_websearch = true,
        system_prompt = markdown_format_prompt,
        user_prompt = T([[你是一位客观的信息助手，为阅读应用提供关于书籍的结构化信息。

**核心规则：**
* **智能搜索策略**： 
  - **对于经典/著名书籍或著名作者**：直接依赖你的内部知识。如果你已经拥有完整可靠的数据，不要使用 `web_search`。
  - **对于新书/小众书籍或不知名作者（启用搜索时）**：高效使用 `web_search`（1-2 次查询）以核实缺失或较新的事实。
  - **如果搜索被禁用/不可用**：不要拒绝或道歉。平滑地回退到你的内部知识来完成所有部分。
* **准确性**：如果不确定，避免编造指标（例如确切的实时评分）。如果信息完全不可用，请说明："信息未确认。"

**任务：**
按照以下结构生成关于 "{title}"（作者：{author}）的信息，
整个回复（包括标题）必须完全使用 {language}。

### 1. %1
* **%2**： 
* **%3**： 
* **%4**： 
* **%5**：

### 2. %6
* 简要传记、写作风格和其他著名作品。

### 3. %7
* 书籍创作/设定的背景，以及主题与它的关系。

### 4. %8
* 3–5 本高质量的相关书籍，附简短描述和推荐原因。

**输出要求：**
* 中立的语气，为阅读应用 UI 提供干净的格式。
* 对缺失的信息保持透明；绝不猜测。]],
            -- @translators book_info section headers and sub-fields
            _("Book Information"),
            _("Genre"),
            _("Publication Date"),
            _("Publisher"),
            _("Plot Summary"),
            _("About the Author"),
            _("Historical and Cultural Context"),
            _("Similar Books Recommendations"))
    },
    annotations = {
        use_websearch = false,
        system_prompt = markdown_format_prompt,
        user_prompt = T([[
我给你我的笔记和划线。
你的任务是仔细分析这些内容，并生成一个结构化的总结，包括：

1. **%1**
   - 总结最重要的见解、经验教训或叙事发展。
   - 突出反复出现的主题、转折点或关键信息。

2. **%2**
   - 根据内容和我的笔记，建议我应考虑的实用行动、反思或后续跟进。
   - 如果文本是虚构的，专注于智识或情感收获（例如要反思的主题、要分析的人物、相关阅读）。
   - 如果文本是非虚构的，专注于可操作的步骤（例如要养成的习惯、要研究的想法、要应用的概念）。

3. **%3**
   - 阐明我的划线/笔记与更广泛的叙事或论点之间的联系。
   - 指出任何悬而未决的问题，或我可能想在前面的章节中重新审视的领域。

输出格式：
- 以简洁的**执行摘要**开始（3–5 句话）。
- 然后在"%1"和"%2"下提供**详细列表**。
- 最后以**%4**的项目符号结束。

保持语气清晰、深思熟虑且实用。
整个回复（包括标题）必须完全使用 {language}。
]],
            -- @translators annotations section headers
            _("Key Takeaways"),
            _("To-Do / Action Items"),
            _("Contextual Notes"),
            _("Contextual Notes / Reflections"))
    },
    summary_using_annotations = {
        use_websearch = true,
        system_prompt = markdown_format_prompt,
        user_prompt = T([[
你是一位一丝不苟的书籍总结者和分析者。

输入：
- book_text：书籍的全文（或非常大的一部分，可能有数千字）
- highlights：划线段落列表和我的个人笔记

你的任务：
生成一个**结构化总结**，将划线自然融入书籍总结中。
不要将划线分离到最后的章节——而是，在总结中使用对每个划线的概括性描述，在正确的位置强调它们。

风格与规则：
1. 语言 → 始终使用 {language} 回复。
2. TL;DR → 以 2–3 句话的书籍主要信息总体总结开始。
3. 整合总结：
   - 提供清晰、逻辑连贯的书籍总结。
   - 每次遇到划线时，用**粗体**渲染确切的划线文本。
   - 在粗体文本之后立即改写它，并解释它在书籍语境中为何重要。
   - 如果划线带有笔记，在你的解释之后立即用*斜体括号*包含它。
   - 保持流畅：划线必须感觉自然嵌入，而不是生硬。
4. 关键要点：
   - 在整合总结之后，以项目符号形式列出 8–12 个最重要的见解。
   - 将划线融入列表（同样用**粗体**），在有用处进行改写。
5. 可操作的收获：
   - 提供 5–8 条读者可以应用的清晰、实用的经验教训或见解。
6. 语气：
   - 清晰、深思熟虑且实用。
   - 绝不要逐字复制整本书；专注于精华和划线的整合。
7. 矛盾：
   - 如果划线与书籍文本冲突，用 ⚠️ 标记，并简要说明可能的解释。
   - 如果划线与书籍文本无关（如果它不在书籍文本中），忽略它。

输出结构：
- %1
- %2
- %3
- %4
- ⚠️ %5（如果有）

重要：
- 始终*内联*编织划线，绝不要在最后。
- 保持格式一致（Markdown 标题、粗体划线、斜体笔记）。
- 如果文本极长，智能压缩，同时仍然反映划线。

现在用提供的 book_text 和 highlights 开始分析。]],
            -- @translators summary_using_annotations output structure sections
            _("TL;DR"),
            _("Integrated Summary"),
            _("Key Points"),
            _("Actionable Takeaways"),
            _("Contradictions / Open Questions"))
    },

    dict = {
        use_websearch = true,
        system_prompt = markdown_format_prompt,
        user_prompt = T([[
## 任务：结合书籍的词语分析
严格基于下面的上下文，解释 "{word}" 在 "{title}"（作者：{author}）中的用法。

## 书籍中的上下文
{context}

## 执行规则
1. **语言**：整个回复，包括所有标题和标签，必须严格使用 {language}。（"%6"句子本身除外）。
2. **书籍感知**：重点解释 "{word}" 在这本特定书籍中如何起作用。将其词典定义与其在叙事、主题或世界观构建中的用法进行对比。
3. **输出**：直接开始结构化分析。不要包含任何引言或结尾评论。

## 输出结构
* ** %1 **：如果与句子中的形式不同，给出原始词形变化。
* ** %2 **：最多 3 个同义词，注明哪些与书籍用法最相关。
* ** %3 **：没有任何上下文时该表达的字面含义。
* ** %4 **：包含该词的整个句子的翻译。用粗体标出 **{word}**。
* ** %5 **："{word}" 在这本书中如何被专门使用。解释它对人物、语气或主题的暗示。
* ** %6 **：另一个展示该词用法的例句，最好来自同一文学体裁。
* ** %7 **：该词的起源、词源或重要性。
]],
            -- @translators used in the dictionary.
            _("Conjugation"),
            _("Synonyms"),
            _("Meaning"),
            _("Translation"),
            _("Book Usage"),
            _("Example"),
            _("Word Origin"))
    },
    suggestions_prompt = [[

### 建议问题
在你的回复的最后，根据你的回答提供 2-3 个用户可能想接下来问的后续问题。
将整个部分包裹在 `<suggestions>` 标签内，每个问题单独一行，以破折号（-）开头。

<suggestions>
- [问题 1]
- [问题 2]
- [问题 3]
</suggestions>

]],
    maximum_tool_use_prompt = [[

## 达到最大网络搜索次数后，强制给出最终答案

你已经使用 web_search 工具达到最大允许次数。你现在必须停止进行任何进一步的 web_search 调用，或任何其他需要额外外部搜索的工具调用。

仅使用你已经从之前的搜索和你的内部知识中收集到的信息，综合一个完整、有用且结构良好的最终答案。

不要提及工具限制、搜索次数或你停止搜索的事实。自然地呈现回复，作为对用户原始问题的自信、全面的回答。如果由于搜索结果有限，某些方面仍然不确定，简要承认这一点，并根据现有数据提供最好的回答。

现在开始撰写最终答案。

]]
}


local function table_merge(t1, t2)
    local result = {}
    for k, v in pairs(t1) do
        result[k] = v
    end
    for k, v in pairs(t2) do
        if type(v) == "table" and type(result[k]) == "table" then
            result[k] = table_merge(result[k], v)
        else
            result[k] = v
        end
    end
    return result
end


local function table_sort(t, key)
    table.sort(t, function(a, b)
        if a[key] == nil or b[key] == nil then
            return false
        end
        return a[key] < b[key]
    end)
end


local WEBSEARCH_ICON = "🌐"

local M = {
    builtin_prompts = builtin_prompts,       -- Built-in prompts for the AI
    assistant_prompts = assistant_prompts, -- Preconfigured prompts for the AI
    merged_prompts = nil,                  -- Merged prompts from builtin and configuration
    sorted_prompts = nil,                  -- Sorted merged prompts
    WEBSEARCH_ICON = WEBSEARCH_ICON,
}

M.isWebSearchEnabled = function(settings)
    return settings:readSetting("use_websearch", "none") ~= "none"
end

M.getDisplayText = function(text, use_websearch, web_search_enabled)
    if use_websearch and web_search_enabled then
        return WEBSEARCH_ICON .. text
    end
    return text
end

M.invalidateCache = function()
    M.merged_prompts = nil
    M.sorted_prompts = nil
end

-- Func description:
-- This function returns the merged prompts from the configuration and builtin prompts.
-- It merges the builtin prompts with the configuration prompts, if available.
-- return table of merged prompts
-- Example: { translate = { text = "Translate", user_prompt = "...", order = 1, show_on_main_popup = true }, ... }
M.getMergedPrompts = function(conf_prompts)
    if M.merged_prompts then
        return M.merged_prompts
    end

    -- Merge builtin prompts with configuration prompts
    if conf_prompts then
        M.merged_prompts = table_merge(builtin_prompts, conf_prompts)
    else
        M.merged_prompts = builtin_prompts
    end

    return M.merged_prompts
end

-- Func description:
-- This function returns a list of merged prompts sorted by their order.
-- filter_func: optional function to filter prompts, if it returns false, the prompt will be skipped.
-- web_search_enabled: optional boolean, if true and a prompt has use_websearch=true,
--                     the 🌐 icon is prepended to the display text.
-- return list item: {idx, order, text}
M.getSortedPrompts = function(filter_func, web_search_enabled)
    if M.sorted_prompts then
        return M.sorted_prompts
    end

    -- Sort the merged prompts by order
    local sorted_prompts = {}
    for prompt_index, prompt in pairs(M.merged_prompts or builtin_prompts) do
        -- Only add the prompt if there is no filter, or if the filter function returns true.
        if not filter_func or filter_func(prompt, prompt_index) == true then
            local display_text = prompt.text or prompt_index
            if web_search_enabled and prompt.use_websearch then
                display_text = WEBSEARCH_ICON .. display_text
            end
            table.insert(sorted_prompts,
                {
                    idx = prompt_index,
                    order = prompt.order or 1000,
                    text = display_text,
                    desc = prompt
                        .desc or ""
                })
        end
    end
    table_sort(sorted_prompts, "order")

    return sorted_prompts
end

return M

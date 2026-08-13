local CONFIGURATION = {
    -- 选择你偏好的 AI 提供商："anthropic"、"openai"、"gemini"、...
    -- 使用下面 provider_settings 中定义的某个配置。
    -- 注意："openai"、"openai_grok" 是使用同一处理代码的不同服务。
    -- 默认使用 DeepSeek 的 Responses API（支持 DeepSeek 服务端原生联网搜索）。
    provider = "responses_deepseek",

    -- Provider-specific settings
    --
    -- NAMING PATTERN: Configuration keys follow the format {handler}_{description}
    -- - The part BEFORE the first underscore determines which API handler is used
    -- - The part AFTER the underscore is just a descriptive name (can be anything)
    --
    -- Examples:
    --   openai_perplexity  → uses 'openai' handler for Perplexity API
    --   openai_grok        → uses 'openai' handler for Grok API
    --   anthropic_websearch → uses 'anthropic' handler with custom settings
    --
    -- This allows you to create multiple configurations using the same handler
    -- with different models, endpoints, or parameters.
    --
    provider_settings = {
        openai = {
            default = true,        -- optional, if provider above is not set, will try to find one with `default =  true`
            visible = true,        -- optional, if set to false, will not shown in the provider switch
            model = "gpt-5.4-mini", -- model list: https://platform.openai.com/docs/models
            base_url = "https://api.openai.com/v1",
            api_key = "your-openai-api-key",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 4096
            }
        },
        openai_grok = {
            --- use grok model via openai handler
            model = "grok", -- model list: https://docs.x.ai/developers/models
            base_url = "https://api.x.ai/v1",
            api_key = "your-grok-api-key",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 4096
            }
        },
        -- OpenAI Responses API — newer /v1/responses endpoint with built-in tools
        -- Prefix "responses" loads the api_handlers/responses.lua handler.
        -- Built-in web_search: set use_websearch = "builtin" in plugin settings
        -- (no external search API key needed). The API handles search directly —
        -- no SerpAPI/Tavily/SearXNG/Exa configuration required.
        -- Supported additional_parameters: temperature, top_p, max_output_tokens,
        -- max_tokens, reasoning, reasoning_effort, store.
        responses_openai = {
            visible = false,       -- optional, set to true to show in provider switch
            model = "gpt-4o-mini", -- model list: https://platform.openai.com/docs/models
            base_url = "https://api.openai.com/v1",
            api_key = "your-openai-api-key",
            additional_parameters = {
                -- temperature = 0.7,
                -- max_output_tokens = 4096,  -- use max_output_tokens instead of max_tokens
                -- reasoning = { effort = "medium" }, -- for reasoning models (o1, o3, etc.)
                -- store = true,  -- store the response for use in the OpenAI dashboard
            }
        },
        -- Example: Responses API via OpenRouter (OpenAI-compatible)
        -- OpenRouter also supports the /v1/responses endpoint.
        -- See: https://openrouter.ai/docs/api_reference/responses/overview
        -- responses_openrouter = {
        --     visible = false,
        --     model = "openai/gpt-oss-20b",
        --     base_url = "https://openrouter.ai/api/v1",
        --     api_key = "your-openrouter-api-key",
        --     additional_parameters = {
        --         max_output_tokens = 4096,
        --     }
        -- },
        anthropic = {
            visible = true,                    -- optional, if set to false, will not shown in the profile switch
            model = "claude-3-5-haiku-latest", -- model list: https://docs.anthropic.com/en/docs/about-claude/models
            base_url = "https://api.anthropic.com/v1",
            api_key = "your-anthropic-api-key",
            additional_parameters = {
                anthropic_version = "2023-06-01", -- api version list: https://docs.anthropic.com/en/api/versioning
                max_tokens = 4096
            }
        },
        -- Anthropic with built-in web search
        anthropic_websearch = {
            visible = false,                   -- optional, if set to false, will not shown in the profile switch
            model = "claude-3-5-haiku-latest", -- model list: https://docs.anthropic.com/en/docs/about-claude/models
            base_url = "https://api.anthropic.com/v1",
            api_key = "your-anthropic-api-key",
            additional_parameters = {
                anthropic_version = "2023-06-01", -- api version list: https://docs.anthropic.com/en/api/versioning
                max_tokens = 4096,
                tools = {
                    { -- enable web search
                        type = "web_search_20250305",
                        name = "web_search",
                        max_uses = 5,
                    },
                }
            }
        },
        gemini = {
            model = "gemini-flash-latest", -- model list: https://ai.google.dev/gemini-api/docs/models , ex: gemini-2.5-pro , gemini-2.5-flash
            base_url = "https://generativelanguage.googleapis.com/v1beta/models/",
            api_key = "your-gemini-api-key",
            additional_parameters = {
                -- temperature = 0.7,
                -- max_tokens = 1048576,
                -- Note: thinking is enabled by default in newer models (gemini-2.5-*, gemini-3.*).
                -- thinking_budget = 0 disables thinking on 2.5 Flash; the handler
                -- auto-converts it to thinkingLevel = "minimal" for Gemini 3 models.
                thinking_budget = 0,
                -- For finer control, use thinkingConfig directly:
                -- thinkingConfig = { thinkingLevel = "minimal" },
            }
        },
        gemini_gemma4 = {
            model = "gemma-4-31b-it", -- model list: https://ai.google.dev/gemini-api/docs/models , ex: gemini-2.5-pro , gemini-2.5-flash
            base_url = "https://generativelanguage.googleapis.com/v1beta/models/",
            api_key = "your-gemini-api-key",
            additional_parameters = {
                -- Note: gemma does NOT support thinkingBudget / thinking_budget option
                thinkingConfig = { thinkingLevel = "minimal" }, -- minimum the reasoning level
            }
        },
        gigachat = {
            model = "GigaChat-2",
            base_url = "https://gigachat.devices.sberbank.ru/api/v1",
            auth_url = "https://ngw.devices.sberbank.ru:9443/api/v2/oauth",
            api_key = "your-authorization-key",
            additional_parameters = {}
        },
        openrouter = {
            model = "google/gemini-2.0-flash-exp:free", -- model list: https://openrouter.ai/models?order=top-weekly
            base_url = "https://openrouter.ai/api/v1",
            api_key = "your-openrouter-api-key",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 4096,
                -- Reasoning tokens configuration (optional)
                -- reference: https://openrouter.ai/docs/use-cases/reasoning-tokens
                -- reasoning = {
                --     -- One of the following (not both):
                --     effort = "high", -- Can be "high", "medium", "low", or "none" (OpenAI-style)
                --     -- max_tokens = 2000, -- Specific token limit (Anthropic-style)
                --     -- Or enable reasoning with the default parameters:
                --     -- enabled = true -- Default: inferred from effort or max_tokens
                -- }
            }
        },
        openrouter_free = {
            --- use another free model with defferent configuration
            model = "openrouter/free", -- model list: https://openrouter.ai/models?order=top-weekly
            base_url = "https://openrouter.ai/api/v1",
            api_key = "your-openrouter-api-key",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 4096,
            }
        },
        -- DeepSeek 原生联网搜索（推荐）
        -- 前缀 "responses" 会加载 api_handlers/responses.lua 处理器，
        -- 走 DeepSeek 的 /responses 端点（OpenAI Responses API 格式）。
        -- 在插件设置中把"网络搜索"选为"模型内置"（builtin）后，
        -- 联网搜索会由 DeepSeek 服务端直接执行，无需 SerpAPI/Tavily/SearXNG/Exa 密钥。
        -- 支持 additional_parameters: temperature, top_p, max_output_tokens,
        -- max_tokens, reasoning, reasoning_effort, store。
        responses_deepseek = {
            default = true,              -- 可选，当上面的 provider 未设置时，会尝试寻找 `default = true` 的配置
            visible = true,              -- 可选，设为 false 则不会显示在提供商切换列表中
            model = "deepseek-v4-flash", -- 模型列表: https://api-docs.deepseek.com/quick_start/pricing
            base_url = "https://api.deepseek.com",
            api_key = "your-deepseek-api-key",
            additional_parameters = {
                temperature = 0.7,
                max_output_tokens = 16384, -- 注意：DeepSeek 推理模型的推理 token 也计入此预算，X-Ray 等重任务建议 >=16384（4096 会导致推理阶段即被截断、正文为空）
                -- 联网搜索由服务端执行，无需在此配置 tools
            }
        },
        -- DeepSeek 对话补全（OpenAI 兼容端点，无内置联网搜索）
        deepseek = {
            visible = false,             -- 可选，设为 false 则不会显示在提供商切换列表中
            model = "deepseek-v4-flash", -- 模型列表: https://api-docs.deepseek.com/quick_start/pricing
            base_url = "https://api.deepseek.com/v1",
            api_key = "your-deepseek-api-key",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 4096,
                -- 思考模式配置（可选）
                -- 对于 DeepSeek-v4，可通过以下方式关闭思考模式以获得更快响应：
                -- thinking = { type = "disabled" },
                -- 或者启用思考模式并控制预算：
                -- thinking = { type = "enabled", budget_tokens = 2000 },
            }
        },
        gemma = {
            -- Gemma models via Google's OpenAI-compatible API or other providers
            -- Automatically detects API type and filters out <thought> tags from Gemma 4 models
            -- (Gemma 2 models don't have this issue, but handler is safe for both)
            
            -- Option 1: Google's OpenAI-compatible API (Recommended for Gemma 4)
            -- Note: Both endpoints work: /v1beta/openai/ or /v1beta/chat/completions
            visible = false,                   -- optional, if set to false, will not shown in the profile switch
            model = "gemma-4-31b-it",
            base_url = "https://generativelanguage.googleapis.com/v1beta/openai",   -- Alternative: base_url = "https://generativelanguage.googleapis.com/v1beta/chat/completions",
            api_key = "your-gemini-api-key",
            additional_parameters = {
                thinking_config = { thinking_level = "minimal" }, -- minimum the reasoning level
                -- temperature = 0.3,
                -- max_tokens = 500,  -- Use "max_tokens" for OpenAI-compatible format
            }
            
            -- Option 2: Ollama or other OpenAI-compatible API (for Gemma 2)
            -- model = "gemma-2-9b-it",
            -- base_url = "http://localhost:11434/v1",
            -- api_key = "gemma",
            -- additional_parameters = {
            --     temperature = 0.7,
            --     max_tokens = 4096
            -- }
            
            -- Option 3: Native Gemini API format (alternative)
            -- model = "gemma-4-31b-it",
            -- base_url = "https://generativelanguage.googleapis.com/v1beta/models/",
            -- api_key = "your-gemini-api-key",
            -- additional_parameters = {
            --     temperature = 0.3,
            --     maxOutputTokens = 500  -- Use "maxOutputTokens" for native Gemini format
            -- }
        },
        openai_perplexity = {
            visible = false,                   -- optional, if set to false, will not shown in the profile switch
            -- Perplexity API is OpenAI-compatible, uses openai handler
            -- Model list: https://docs.perplexity.ai/guides/model-cards
            model = "sonar-pro",
            base_url = "https://api.perplexity.ai",
            api_key = "pplx-your-api-key",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 4096
            }
        },
        openai_perplexity_reasoning = {
            visible = false,                   -- optional, if set to false, will not shown in the profile switch
            -- Perplexity reasoning models for complex tasks
            model = "sonar-reasoning-pro",
            base_url = "https://api.perplexity.ai",
            api_key = "pplx-your-api-key",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 8192
            }
        },
        ollama = {
            model = "your-preferred-model",        -- model list: https://ollama.com/library
            base_url = "your-ollama-api-endpoint", -- ex: "https://ollama.example.com/v1"
            api_key = "ollama",
            additional_parameters = {}
        },
        mistral = {
            model = "mistral-small-latest", -- model list: https://docs.mistral.ai/getting-started/models/models_overview/
            base_url = "https://api.mistral.ai/v1",
            api_key = "your-mistral-api-key",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 4096
            }
        },
        groq = {
            model = "llama-3.3-70b-versatile", -- model list: https://console.groq.com/docs/models
            base_url = "https://api.groq.com/openai/v1",
            api_key = "your-groq-api-key",
            additional_parameters = {
                temperature = 0.7,
                -- config options, see: https://console.groq.com/docs/api-reference
                -- eg: disable reasoning for model qwen3, set:
                -- reasoning_effort = "none"
                -- 
                -- groq free API limit waits (default 15 secs)
                groq_wait_seconds = 15,
            }
        },
        groq_qwen = {
            --- Recommended setting
            --- qwen3 without reasoning
            model = "qwen/qwen3-32b",
            base_url = "https://api.groq.com/openai/v1",
            api_key = "your-groq-api-key",
            additional_parameters = {
                temperature = 0.7,
                reasoning_effort = "none"
            }
        },
        openai_modelstudio = {
            -- Alibaba Cloud Model Studio (Qwen) via OpenAI-compatible endpoint
            model = "qwen3.6-flash",
            base_url = "https://{WorkspaceId}.{Region}.maas.aliyuncs.com/compatible-mode/v1",
            api_key = "your-modelstudio-api-key",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 4096,
                -- Set to false to disable reasoning/thinking for low latency
                enable_thinking = false,
                -- Alternatively, if enable_thinking is true, set a budget for thinking tokens (e.g. 512 or 1024)
                -- thinking_budget = 1024,
            }
        },
        openai_azure = {
            endpoint = "https://your-resource-name.openai.azure.com/your-deployment-name/", -- Your Azure OpenAI resource endpoint
            model = "your-deployment-name",         -- Your model deployment name
            api_key = "your-azure-api-key",         -- Your Azure OpenAI API key
            temperature = 0.7,
            max_tokens = 4096
        },
        serpapi = {
            -- External Search Tool API: SerpAPI, free tier: 250 searchs / month
            -- https://serpapi.com/
            api_key = "your-serp-api-key"
        },
        tavilyapi = {
            -- External Search Tool API: Tavily, free tier: 1000 searchs / month
            -- https://www.tavily.com/ 
            api_key = "your-tavily-api-key"
        },
        searxngapi = {
            -- External Search Tool API: SearXNG, opensource and free, hosted on you own server.
            -- https://github.com/searxng/searxng
            base_url = "https://you-searxng-address"
            -- keys not needed
        },
        exaapi = {
            -- External Search Tool API: Exa.ai, semantic search for AI agents.
            -- Free tier: 100 searches/month. Get key at https://dashboard.exa.ai/api-keys
            -- Docs: https://exa.ai/docs/reference/search-api-guide-for-coding-agents
            api_key = "your-exa-api-key"
        }
    },

    -- Optional features
    features = {
        hide_highlighted_text = false,         -- Set to true to hide the highlighted text at the top
        hide_long_highlights = true,           -- Hide highlighted text if longer than threshold
        long_highlight_threshold = 500,        -- Number of characters considered "long"
        -- system_prompt = "You are a helpful AI assistant. Always respond in Markdown format.", -- Custom system prompt for the AI ("Ask" button) to override the default, to disable set to nil
        -- ！！！中文适配版注意！！！
        -- 本插件已改名为 assistant_zh.koplugin，下面的更新地址仍指向原作者仓库（assistant.koplugin）。
        -- 若保留原地址：1) 会提示"有新版本"（实际上是对原版提示）；2) OTA 下载的是原版压缩包，
        -- 由于目录名不匹配（assistant.koplugin ≠ assistant_zh.koplugin），更新会失败、不会覆盖本适配版。
        -- 建议二选一：
        --   方案 A（推荐，本地使用）：updater_disabled = true 关闭更新检查；
        --   方案 B（自己维护 fork）：把 update_check_url / ota_github_repo 改为你自己的 fork 仓库。
        updater_disabled = false,              -- 设为 true 可关闭更新检查（中文适配版建议按上面说明处理）
        update_check_url = "https://api.github.com/repos/omer-faruq/assistant.koplugin/releases/latest", -- URL for checking latest release
        ota_github_base = "https://github.com", -- GitHub proxy base URL for OTA updates
        ota_github_repo = "omer-faruq/assistant.koplugin", -- GitHub repository for OTA updates
        default_folder_for_logs = nil,         -- Set the default folder for auto saved logs, nil for the same folder as the book, ex: "/mnt/onboard/logs/" for Kobo , "/mnt/us/documents/logs/" for Kindle
        max_text_length_for_analysis = 100000, -- max text length to be used on xray-recap-book analyzes,
        max_page_size_for_analysis = 250,      -- maximum page size to be used on xray-recap-book analyzes (for page-based documents, ex: PDF)

        -- Term X-Ray context expansion settings (for analyzing characters, objects, places, concepts, magic)
        -- NOTE: The following settings are optimized to provide ~40k input tokens per term x-ray lookup, using ~10% of a 400k token context window.
        -- This allows rich analysis of characters, magic systems, plot elements, and relationships in fantasy books.
        term_xray_context_sentences_before = 5, -- Number of sentences to include BEFORE matching sentences for context (captures descriptions, setup)
        term_xray_context_sentences_after = 5,  -- Number of sentences to include AFTER matching sentences for context (captures effects, consequences)
        -- These settings help capture pronouns (he/she/it/that) and narrative context that the LLM needs for complete analysis
        -- Increase to 3+ for complex magic systems or concepts; decrease to 1 for quick summaries
        -- Example: For "the Ring", before context captures "The Dark Lord had created..." and after captures "...His mind began to cloud"

        -- LexRank algorithm configuration for intelligent context selection
        -- LexRank scores sentences based on importance and relevance to identify key content.
        -- Suggested values: 1000-2000 (process quickly), 2500 (recommended), 5000+ (exhaustive analysis)
        lexrank_max_sentences = 2500,

        -- What percentage of high-ranking sentences should be selected? Higher = more inclusive.
        -- 0.70 (70%): Conservative, quality-focused sentences only
        -- 0.90 (90%): Balanced, includes most important content
        -- 0.99 (99%): Comprehensive, nearly all ranked content included
        lexrank_min_selection_percentage = 0.99,

        -- Upper bound on sentence selection. Prevents over-selection in smaller texts.
        -- 0.85 (85%): Conservative approach, focuses on best matches
        -- 1.0 (100%): Includes all available context material
        lexrank_max_selection_percentage = 1.0,

        -- Relevance threshold for sentences containing the searched term. Lower = more inclusive.
        -- 0.05: Strict filtering, only very relevant term matches
        -- 0.01: Inclusive, captures weaker term relevance
        -- 0.005: Exhaustive, includes tangential mentions
        lexrank_threshold_term_specific = 0.01,

        -- Relevance threshold for general context sentences. Lower = more inclusive.
        -- 0.05: Strict filtering, high-relevance background context only
        -- 0.01: Balanced, includes good supporting content
        -- 0.005: Comprehensive, captures all contextual material
        lexrank_threshold_general = 0.01,

        -- Fallback threshold when not enough sentences are found. Very permissive.
        -- 0.02: More selective fallback
        -- 0.005: Very inclusive fallback
        lexrank_threshold_very_inclusive = 0.005,

        -- Term-specific context settings
        -- How many surrounding sentences to include around term mentions?
        -- 5: Minimal context (focuses on term itself)
        -- 10: Moderate context (includes narrative details)
        -- 15+: Extensive context (shows full scene/paragraph)
        term_filter_context_window = 15,

        -- Hard character limit for total context sent to LLM. Controls token usage.
        -- 50000 chars (~12k tokens): Quick lookups, lighter processing
        -- 100000 chars (~25k tokens): Balanced context for rich analysis (recommended)
        -- 200000 chars (~50k tokens): Comprehensive context, uses more of context window
        term_xray_max_characters = 100000,

        -- These are prompts defined in `assistant_prompts.lua`, can be overriden here.
        -- each prompt shown as a button in the main dialog.
        -- The `order` determines the position in the main popup.
        -- The `show_on_main_popup` determines if the prompt is shown in the main popup
        -- The `show_on_dictionary_popup` determines if the prompt is shown in the dictionary popup ( max 3 including the built-in ones)
        -- Set `visible = false` to hide the prompt from all popups.
        -- Available placeholders to use in the prompts: {user_input},{highlight},{title},{author},{language},{progress}
        prompts = {

            -- hide some prompts to keep the UI clean
            -- simplify           = { visible = false, }, -- hide from everywhere

            --
            -- example of adding a user-defined prompt:
            -- myprompt = { text ="Prompt Title", system_prompt = "you are a helpful assistant.", user_prompt = "describe the following text in detail: {highlight}", order = 50, show_on_main_popup = true, },

        },

        book_level_prompts = {
            -- for an example of a user-defined book-level prompt, see: https://github.com/omer-faruq/assistant.koplugin/wiki/configuration#5-book-level-custom-prompts
        },

        -- AI Recap configuration
        -- If you want to override the default prompts, you can uncomment and modify the following lines:
        -- recap_config = {
        --   system_prompt = "",
        --   user_prompt = ""
        -- },
    }
}

return CONFIGURATION

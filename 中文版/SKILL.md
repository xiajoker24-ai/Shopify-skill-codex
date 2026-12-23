---
name: shopify-art-product-listing
description: "根据提供的图片创建或更新 Shopify 油画商品列表，包括受控元数据、价格、商品 SEO、WebP 媒体和图片替代文本。适用于本店的艺术品商品上架流程，不适用于一般 Shopify 商品目录操作。"
---

# Shopify 艺术品商品上架

使用此工作流，根据一张或多张提供的艺术作品图片，为 GALLERYOILART 创建或更新商品。用户会在对话或自动化任务中提供每件商品对应的主要风格映射；根据该映射确定受控 Product series 和标题中的主要风格。提供的艺术作品图片是商品级主题、主色、形状、作品名称、描述、SEO、价格和元字段的依据。商品标题由指定的主要风格和一个简洁、符合画作实际可见内容的作品名称组成；标题中绝不包含颜色词。不得推断图片无法支持的事实。

## 已连接的 Shopify 工具

调用此技能时，使用已经连接的 Shopify MCP 商品、媒体、文件和元字段工具完成用户要求的店铺操作。用户只需调用此技能；不要要求用户指定 Shopify 连接器或 MCP 工具。执行变更前，只检查创建当前商品所需的 Shopify Files、元字段定义和媒体资源。不要搜索 Shopify 商品目录、检查历史商品或上架惯例，也不要检查提供的艺术作品是否已经上架。所有新商品的 Shopify 状态均设为 `DRAFT`。不填写或更改销售渠道，也不查询发布资源。对于多商品请求，按商品文件夹逐组处理：上传一组商品的完整图片，立即创建并验证该商品，然后再处理下一组。不要等所有文件夹的图片都上传完才创建商品。对当前商品组内的图片上传使用有界并发，不要逐张串行等待。如果 Shopify MCP 工具不可用、账户未连接，或 MCP 无法提供必要操作或已保存状态，则说明相应步骤未完成；绝不能改用 Chrome 集成、浏览器自动化、计算机操作工具、截图或 Shopify Admin 网页界面。

### 按批次缓存 Shopify 资源

处理多商品批次时，在批次开始时解析固定的 Shopify 资源，并将其保存在该批次的状态中：所需商品元字段定义，包括 `custom.fmq_metafield` 和 `custom.color`；以及 `GALLERYOILART1` 和 `GALLERYOLART2` 已就绪且文件名主干完全匹配的 Shopify Files 记录和文件 ID。同一批次中的每件商品都复用这些已解析的 ID 和定义。不要为每件商品重复查询相同的元字段定义或固定文件。不要将缓存带入之后独立的任务，也不要假设之前运行缓存的 ID 仍有效。如果缓存资源在批次期间遭拒、被删除、不再就绪或以其他方式证实已过期，只暂停受影响的操作，刷新该资源一次，更新批次缓存后继续，不要重复无关查询。

### 已确认的固定 Shopify Files

对于本店，只要以下经用户确认的固定 Shopify Files 记录仍处于就绪状态，且属于有效的 `MediaImage` 文件，就使用它们：

- `GALLERYOILART1`：`gid://shopify/MediaImage/46140091334896`
- `GALLERYOLART2`：`gid://shopify/MediaImage/46140091367664`

每个批次开始时，直接读取这两个 ID，确认其规范化后的显示文件名主干完全匹配、状态为 `READY`，且 MIME 类型为 `image/webp`。所有提供的艺术作品图片之后，按上述顺序使用这两张图片。若任一记录不可用、不再就绪或与要求的文件名主干不符，暂停并请用户指示；不要自动选择名称相近的其他文件。

## 商品标题编号

使用当前的 `shopify_all_products.xlsx` 作为商品记录和编号来源。本项目当前文件为 `outputs/shopify-products-20261009/shopify_all_products.xlsx`；如果本次任务提供了更新的版本，则使用新版本。读取 `商品列表` 工作表的 `商品标题` 列。新上架商品不再读取或更新 `产品标题编号登记表.xlsx`。

### 商品标题构造

- Shopify 最终商品标题格式为 `[主要风格] [作品名称] [标题代码]`；主要风格与作品名称之间恰好一个空格，标题代码前也恰好一个空格。
- `Base Product Name`（基础商品名称）仅由**主要风格**和**作品名称**组成。不要添加 `Artwork`、`Painting` 或 `Wall Art` 等通用商品类型词。对每件商品，采用用户在对话或自动化任务中提供的主要风格映射，选定受控 `Product series`，并严格使用下表中的标题前缀。不要通过拆分系列标识或自动转换大小写来生成前缀，也不要仅凭图片改选其他系列。如果某件商品的映射缺失或不明确，应在创建该商品前询问。

  | Product series | 商品标题中的主要风格 |
  | --- | --- |
  | `textured-3d-art` | `Textured 3d` |
  | `pop-art` | `Pop Art` |
  | `western-cowboy-art` | `Western Cowboy` |
  | `landscape-art` | `Landscape Art` |
  | `floral-tree-art` | `Floral Tree` |
  | `animal-art` | `Animal Art` |
  | `abstract-art` | `Abstract Art` |
  | `sea-beach-art` | `Sea Beach` |
  | `vintage-art` | `Vintage Art` |
  | `portrait-art` | `Portrait Art` |
  | `folk-art` | `Folk Art` |
- 作品名称必须是一个原创英文作品标题，长度为 **2–4 个单词**。作品名称中不得包含风格前缀、标题代码、引号或解释文字。
- 作品名称必须严格依据画作本身。只检查画作图像内部的内容；忽略房间、家具、墙面、画框、布景、相机角度以及展示环境中的其他所有元素。
- 首先综合评估画面中各对象的物理尺寸、位置、对比度、色彩醒目程度及其在构图视觉中心中的作用，从而识别核心主题。将构图占比最大且视觉优先级最高的对象作为标题的主要主题；不要仅因较小细节独特就自动选它。
- 接下来，判断核心主题与整幅画共同营造的真实诗意氛围。只考虑作品可见地支持的情绪、动势、光线、色彩和谐及艺术调性。核心主题决定标题写什么，作品可支持的氛围决定标题的感觉。
- 自然地结合主题与氛围，使作品名称准确对应画作的实际内容。名称应积极、诗意、优雅、富有感染力、艺术性精致并带来愉悦感，同时符合当代美国艺术市场的自然表达和可信度。
- 绝不编造画作未能直观支持的故事、象征性图像、身份、地点、事件、关系、概念或情绪。对于抽象艺术，应从实际可见的形态、结构、构图、动势、节奏、光线、色彩关系或肌理中取名，不要强加无关概念。可在内部解读时参考可见颜色，但作品名称和最终商品标题仍不得出现颜色词。
- 拒绝通用、陈词滥调、过度抽象、商业感过强、负面、与作品无关、生硬、晦涩、夸张或明显由 AI 生成的名称。避免 `Eternal Beauty`、`Whispers of the Soul` 和 `Timeless Elegance` 这类脱离作品的短语。使用自然、优雅、地道的美国英语，不要直译中文诗意表达。
- 如果标题去掉句首冠词仍然自然，就不要无必要地使用 `The`、`A` 或 `An`。
- 最终确定前，在内部按此顺序核验：识别优先级最高的核心主题；判断整幅画所支持的氛围；结合主题和氛围；确认每个词都有可见作品依据；然后选出最准确有力的 2–4 词标题。
- 只选定一个最终作品名称。作品名称结果中不得输出分析、解释、备选项、编号、引号或其他文字。

- 分配标题代码前，扫描 `shopify_all_products.xlsx` 中所有非空商品标题，提取标题末尾由 `#`、两个大写字母和三位数字组成的代码。忽略两字母前缀，在**全部**代码中查找最大的三位数字序号。不得把工作表的 `编号` 行号列当作标题序号。根据所选主要风格的历史商品标题或用户提供的映射，使用该风格已确定的两字母前缀；不得沿用全局最大编号的前缀。对于 `folk-art`，始终使用固定的两字母前缀 `FA`，即使尚无 Folk Art 历史标题也不例外。其他风格的前缀如果不存在或不明确，则在创建商品前请用户决定。
- 下一个序号等于全局最大序号加一。同一批次内，每确认创建一件 Shopify 商品，序号就递增，不受风格前缀影响。商品创建前失败不占用序号。如果创建结果不确定，必须先查清结果，才能分配下一个序号，避免已有商品与新商品重复编号。
- 保留标题代码格式：`#` 加两字母前缀和三位序号，序号范围为 `001` 至 `999`；代码以恰好一个空格接在完整标题末尾。如果下一序号超过 `999`，则暂停并请用户决定。例如，若工作簿中的最大代码为 `#WC593`，新上架的 `Textured 3d` 商品使用 `#TE594`。
- Shopify 商品创建和最终标题确认后，在分配下一个编号或结束任务之前，立即在 `shopify_all_products.xlsx` 的下一条 `编号` 行记录已确认的 `商品标题`。从 Shopify 读回并确认后，再填写现有的 `价格（USD）` 和 `FMQ Metafield` 列；尚未确认的字段留空。即使后续上架步骤失败，已在 Shopify 存在的商品也占用该编号。如果工作簿缺失、已知遗漏了更新的商品，或无法安全读取或更新，则停止编号并取得当前数据。不得通过搜索 Shopify 商品来分配编号或重建工作簿。

## 商品状态

- 所有新创建的商品必须保持 Shopify 状态为 `DRAFT` /“草稿”。除非用户明确提出不同要求，否则绝不将商品状态设为 `ACTIVE` /“已发布”。
- 本工作流不设置、更改或核验任何发布渠道或销售渠道。

## 商品组织

对每个创建或更新的商品，将 Shopify 商品类型和供应商准确设为 `GALLERYOILART`。这是固定店铺值，不得根据作品、标题、标签或 SEO 推断。即使 `Wall Art` 出现在商品标题或相关标签中，也绝不能将其作为商品类型。

## 受控值

每个列表中恰好选择一个值。不得创建、删除或更改受控值或元字段定义。

- 形状：`rectangle`、`square`、`Vertical rectangle`、`Panoramic`、`double couplet`、`Sanlian`。
- 颜色：`Beige`、`Black`、`Blue`、`Bronze`、`Brown`、`Clear`、`Gold`、`Gray`、`Green`、`Navy`、`Orange`、`Pink`、`Purple`、`Red`、`Rose gold`、`Silver`、`White`、`Yellow`。
- 艺术家标签：`artist-victor-stein-hyperrealism-art`、`artist-victor-stein-portrait-art`、`artist-julian-price-pop-art`、`artist-ava-kingsley-transitional-art`、`artist-ava-kingsley-folk-art`、`artist-noah-whitman-textured-3d-art`、`artist-emma-jensen-floral-tree-art`、`artist-clara-dubois-animal-art`、`artist-liam-oconnell-landscape-art`、`artist-marco-leone-western-cowboy-art`、`artist-sofia-bennett-sea-beach-art`、`artist-adrian-hesse-minimalist-art` 或 `artist-elise-morgan-abstract-art`。
- 商品系列：`textured-3d-art`、`pop-art`、`western-cowboy-art`、`landscape-art`、`floral-tree-art`、`animal-art`、`abstract-art`、`sea-beach-art`、`vintage-art`、`portrait-art` 或 `folk-art`。

严格按下表将 Product series 映射到艺术家标签，不得编造或替换艺术家标签。`vintage-art` 不要求艺术家标签映射；选择该系列时，省略艺术家标签。

| Product series | 艺术家标签 |
| --- | --- |
| `textured-3d-art` | `artist-noah-whitman-textured-3d-art` |
| `pop-art` | `artist-julian-price-pop-art` |
| `western-cowboy-art` | `artist-marco-leone-western-cowboy-art` |
| `landscape-art` | `artist-liam-oconnell-landscape-art` |
| `floral-tree-art` | `artist-emma-jensen-floral-tree-art` |
| `animal-art` | `artist-clara-dubois-animal-art` |
| `abstract-art` | `artist-elise-morgan-abstract-art` |
| `sea-beach-art` | `artist-sofia-bennett-sea-beach-art` |
| `portrait-art` | `artist-victor-stein-portrait-art` |
| `folk-art` | `artist-ava-kingsley-folk-art` |

形状根据艺术作品格式确定：横向矩形 = `rectangle`；正方形 = `square`；纵向矩形 = `Vertical rectangle`；全景 = `Panoramic`；双联画 = `double couplet`；三联画 = `Sanlian`。选定的形状、定价形状、形状标签和 FMQ Metafield 值在概念上必须分别处理：例如，提供的白色山景三联画仍属于 `Sanlian` 形状，但其 `custom.fmq_metafield` 值必须是 `double couplet`。本店特定的 FMQ 映射不会改变面向顾客的视觉描述：Product Specifications 中的 `Format` 仍应根据图片写成 `3-Panel Triptych` 或 `3-Panel Panoramic Triptych`。

## 价格与店铺元字段

根据选定形状设置唯一变体价格：

| 形状 | 价格 |
| --- | ---: |
| rectangle | 200 |
| square | 200 |
| Vertical rectangle | 180 |
| Panoramic | 182 |
| double couplet | 241 |
| Sanlian | 296 |

三联画使用 `Sanlian` 形状和 `296` 价格，即使它的 FMQ Metafield 值为 `double couplet`。双联画使用 `double couplet` 形状和 `241` 价格。

本店现有商品元字段如下：

- `custom.fmq_metafield`（FMQ Metafield / 价格元字段）：通常写入选定的形状值，而不是数字价格。例外：选定形状为 `Sanlian` 时，此元字段写入 `double couplet`，但形状分类和标签仍使用 `Sanlian`，价格仍为 `296`。
- `custom.color`（颜色）：写入选定的受控颜色。

不得生成、写入或更新 `custom.product_subtitle`（Product Subtitle）。如果店铺尚未定义替代形状、系列或价格元字段，不得创建它们。

SKU 和条码留空。停用库存跟踪，也不要设置库存数量。

## 内容与标签

使用自然的美国英语。避免关键词堆砌、泛泛的 AI 营销用语和无依据的材料声明。在本工作流中，`100% Hand-painted`、固定的尺寸选择说明和 `Arrives ready to hang` 均视为已确认的店铺标准事实。优先使用已确认的商品材质信息；否则按照下文 Product Specifications 的媒介规则判断所提供的作品图片。只有在提供的图片中可见或商品信息已确认时，才能描述其他材料、原创性、肌理、立体浮雕或工艺主张。

- **Shopify 商品标题：**遵循上述“商品标题构造”规则。只使用根据选定的 Product series 得出的主要风格和唯一一个 2–4 词作品名称；不得添加 `Artwork`、`Painting`、`Wall Art` 或其他通用商品类型词，且绝不包含颜色词。标题末尾追加根据 `shopify_all_products.xlsx` 确定的标题代码，前面恰好一个空格。不得使用 Shopify 商品搜索来分配编号、推断历史命名惯例或检查重复。由于禁止使用通用商品类型词，不得为了达到目标字符数而填充标题；准确性、自然表达和规定结构优先于长度。
- **商品描述：**只输出有效 HTML，绝不使用 Markdown。严格遵循以下章节顺序、标签和布局；不得添加章节或调整字段顺序。文案应简洁、自然、符合美国英语表达，并具体对应提供的艺术作品。完整描述通常为 250–400 词，不得填充内容或重复主张。不得添加 `Title` 行，也不得在描述中重复 Shopify 商品标题；直接以 `The Artwork &amp; Craftsmanship` 标题开始。

  1. 以 `<h4>The Artwork &amp; Craftsmanship</h4>` 开始，只写一段，不超过 60 个英文单词。该段先描述可见的画面主题、构图和风格，再仅在可见或已确认时描述工艺细节。虽然成品描述中 `Medium` 排在后面，但撰写工艺部分前应先确定 `Medium`。本节所有关于颜料材质、笔触、表面肌理和浮雕感的描述，都必须依据最终确定的 `Medium` 编写；两处的材质与肌理程度必须一致，不得在本节额外加入 `Medium` 无法支持的工艺或材质细节。由于手绘是已确认的店铺标准事实，可以称作品为手绘。只有在提供的图片或已确认的商品信息支持时，才能提及画布、原创性或光效。在有依据时，自然提及相配的室内风格。不得照抄示例文案中未经独立证实的主张。
  2. 添加 `<h4>Product Specifications</h4>`，后接一个 `<ul>`，其中恰好包含以下六个 `<li>` 项目，并按此顺序排列。遵循以下措辞和图片分类规则；不得省略字段或增加其他规格。

     - **Type：**按 `100% Hand-painted` + 图片及选定 Product series 支持的作品类别或主要风格 + `Wall Art` 编写，单词之间自然留空，类别使用标题式大小写。例如 `100% Hand-painted Pop Art Wall Art` 或 `100% Hand-painted Landscape Wall Art`。保持简洁。此字段说明作品类型，不是颜料材质；不得仅凭外观加入 `oil painting` 或 `acrylic painting`。不得写入面板数量、尺寸或颜色名称。
     - **Format：**说明可见的艺术作品形状和面板布局。根据情况使用 `Landscape Rectangle`、`Square`、`Vertical Rectangle`、`Panoramic`、`2-Panel Diptych` 或 `3-Panel Triptych`。如果形状特征清晰可见，可增加有用的修饰语，例如 `3-Panel Panoramic Triptych`；单幅作品绝不能称为双联画或三联画。
     - **Medium：**如有已确认的作品颜料材质，以真实信息为准。否则综合观察颜料表面、笔触、肌理厚度及颜色融合，不能仅凭艺术风格或题材判断。细腻流畅的笔触、自然的色彩融合、柔和渐变及平涂或薄涂倾向油画颜料；轻微至厚重的凸起肌理、块状颜料堆积、不规则刮刀纹理及明显的颜料覆盖痕迹倾向丙烯颜料。只有图片证据足够支持时，才选用 `Oil paint on canvas` 或 `Acrylic paint on canvas`；若图片无法可靠判断，应获取真实材质信息，不得把视觉猜测写成已验证事实。随后根据实际可见质感，简洁添加 `with a smooth, flat painted surface`、`with subtle brushstrokes`、`with raised texture`、`with palette knife texture` 或 `with thick impasto texture` 等描述。准确反映肌理程度，不得固定套用某个示例、夸大厚度、添加看不到的特征或混用两种颜料。例如 `Oil paint on canvas with a smooth, flat painted surface`。只有商品信息已确认使用塑形膏（modeling paste）时才提及。面向顾客的 Medium 项应为一行自然、专业的美式英语，不附解释或判断过程。
     - **Sizes Available：**始终准确写为 `Multiple dimensions available <em>(Please select your preferred size from the dropdown menu)</em>`。
     - **Colors：**指出作品的主要可见颜色，并用自然的美国英语描述，通常使用两到四个具体颜色词；例如 `Matte white, dove gray, and earthy neutral undertones`。此处的描述性配色不受单个受控 `custom.color` 值限制，但必须符合图片。
     - **Installation：**始终准确写为 `Arrives ready to hang`。

     每一项按 `<li><strong>[Label]:</strong> [value]</li>` 格式输出。以上两个固定值是店铺标准商品信息，每件作品都必须保持不变。手绘声明也是此工作流中的店铺标准事实。除非另有依据，不得添加关于随附五金件、原创性、确切尺寸或其他材料的主张。
  3. 添加 `<h4>Sizing &amp; Placement Guide</h4>`，后接一个 `<ul>`，其中按以下确切顺序包含三个 `<li>` 项目，并使用所示加粗标签：`Ideal Scale:`、`Pro Hanging Tip:` 和 `Styling:`。根据选定形状和可见格式提供有条件且实用的摆放建议，例如适合的墙面或家具位置。仅对多面板作品提及面板间距，除非确切间距已确认，否则只给一般建议。不得编造作品尺寸、家具尺寸或安装要求。造型建议可提及相配的装饰材料或室内风格，但必须适合可见作品，并明确作为建议而非商品事实。
  4. 添加 `<h4>Shipping &amp; Returns</h4>`，后接一段简短文字，引导读者查看 `<a href="https://galleryoilart.com/policies/shipping-policy">Shipping &amp; Delivery</a>` 和 `<a href="https://galleryoilart.com/policies/refund-policy">Refund &amp; Return</a>`，了解当前制作、运输和退货政策。不得编造制作、包装、运输或退货承诺。

  使用符合此布局的语义化 HTML：四个 `<h4>` 标题；第一部分恰好一段且不超过 60 个英文单词；第二和第三部分使用上述无序列表。描述中不得出现单独的 Title 段落。每个段落和列表项都必须独立表达清晰、有用的信息。提供的山景三联画示例仅用于说明规格格式；每个新商品的 Type、Format、Medium 和 Colors 都必须根据对应新图片重新判断。除非当前商品有依据，否则不要沿用示例中的塑形膏、厚涂、确切配色、室内环境、尺寸、随附五金件、包装或运输细节。固定的尺寸选择说明和可悬挂状态说明仍为必填。自然覆盖相关搜索意图，不得堆砌关键词、添加无依据的主张、使用泛泛的 AI 营销语言或重复内容。
- **SEO 标题：**55–65 个字符，包含核心商品和风格关键词；可以自然地使用 `GALLERYOILART`。
- **SEO 描述：**145–160 个字符，清晰涵盖作品、视觉特征/风格和搜索意图。

为选定的形状、艺术家（如适用）、商品系列、颜色和相关 SEO 词添加标签。概念上的必需顺序为：形状、艺术家标签（如适用）、商品系列标签、颜色、商品系列字段，然后是 3–7 个高度相关的标签。Shopify 可能会按字母排序并去重标签，因此必须核验所有必需标签确实存在，不要依赖显示顺序。将选定的受控颜色也作为标签。商品系列标签与商品系列字段使用同一值。

## 图片

所有提供的商品图片都已经是 WebP 文件。不要转换图片，也不要调用 `convert-to-webp.sh` 或 `cwebp`。上传前，确认每个提供的文件都是 WebP 且小于 350 KB；如果不符合要求，应请求用户提供合规的 WebP 替换文件，不要自行转换。按以下格式生成小写、连字符分隔的最终文件名：`core-subject-main-style-main-color-wall-art.webp`。不得使用空格、下划线、无意义序号、`IMG`、`DSC` 或 `AI`。

重命名或上传前，先为 `待上架` 下的每个商品文件夹创建有序的源图片清单。使用文件夹内图片文件名的顺序，并采用不区分大小写的自然排序作为上传提交顺序，使数字部分按数值而非字典顺序排序（`1.webp`、`2.webp`、`10.webp`）。忽略隐藏文件、系统元数据、子文件夹和非图片文件。整个文件名生成、上传提交、媒体关联和重试期间都要保留此清单；重命名后的文件名绝不能重新排序以生成新的提交顺序。如果用户提供明确的图片顺序清单，则遵循该清单。Finder 中仅靠手动图标排列、且未由文件名或明确清单记录的顺序无法可靠恢复；不得声称保留了这种顺序。

为每张图片分别根据其内容生成专属文件名和替代文本。商品级字段根据所有提供的艺术作品图片确定。替代文本写成一个连字符分隔的句子，包含该图片可见的主题、风格、主色和场景。例如：`Textured-abstract-green-and-blue-ocean-wave-oil-painting-in-a-coastal-bedroom`。不要使用泛化标签，也不要描述看不到的内容。

按源图片清单记录的顺序处理并关联已重命名的 WebP 文件，先提交清单中的第一张图片。上传后不得进行顺序核验、CDN 下载、图片内容比较、感知哈希匹配或商品媒体重新排序。接受 Shopify 返回的媒体顺序。如果现有 Shopify 图片需要更改文件名，应先以正确文件名上传替代图片，确认成功后再替换旧媒体；仅更新媒体替代文本无法重命名文件。

### 批量上传执行

- 将每个商品文件夹视为一个上传组。除非用户指定其他顺序，否则按请求中的文件夹顺序处理；只有当前组商品已经完成创建和验证，或在允许的重试后失败，才能开始下一组的图片上传。
- 对整个分组流程设置文件夹级故障边界。本地验证错误、图片上传失败、商品创建错误、字段/媒体变更错误或最终核验错误都仅影响当前文件夹：记录失败阶段和原因，释放当前组；在商品创建结果和工作簿记录都已确认时，继续处理下一个数字文件夹。异常不得逃逸到批次循环或中止后续文件夹。后续运行只有在用户明确要求时才重试失败文件夹。
- 只有批次级安全条件才能暂停整个批次，例如 `shopify_all_products.xlsx` 缺失、过期或在处理期间变动、存在并发运行、工作簿读写不安全、Shopify 身份验证或权限失败、无法解析/刷新固定批次资源，或无法通过已知商品 ID 或 handle 恢复的不确定创建结果。不要将这些条件与单个文件夹的上传或商品失败混为一谈。
- 仅为当前活动组完成源图片清单、符合要求的最终文件名和每张图片专属的替代文本后再上传。维护稳定映射，记录每个上传请求对应的文件夹和清单索引。不要把所有待处理文件夹的图片集预先统一计算或作为全局上传任务上传。
- 使用有界并发上传当前活动组提供的艺术作品图片。默认并发上限为该组内 5 个同时进行的图片上传请求。不得启动无界数量的上传。
- 上传完成顺序可能与提交顺序不同。使用 `Promise.allSettled` 或等效的全结果机制收集当前组所有请求结果，并记录每个成功上传的 Shopify 文件 URL 或文件 ID，以及每个失败源文件的原始清单索引。不得根据完成时间或重命名后的文件名重建顺序。
- 每张失败图片单独重试一次。若上传结果不确定或请求超时，在重试前按准确的目标文件名查询 Shopify Files；若存在已就绪的完全匹配文件，则复用它，不要因首次响应丢失而创建重复文件。
- 不得重新上传已经成功的图片。如果重试后仍失败，不得创建该组商品；报告失败情况并继续下一个商品组。
- 当前组所有提供的艺术作品图片一旦确认上传成功，立即按源清单顺序恢复其结果，接着添加 `GALLERYOILART1`，再添加 `GALLERYOLART2`，分配下一个全局标题序号，然后创建商品；不要等待其他组。Shopify 确认商品创建及标题后，将其记录到 `shopify_all_products.xlsx`，完成核验后再开始下一组。
- 隔离每个文件夹的清单、上传结果、商品和分配的代码。某组失败时，不得将已确认存在于 Shopify 的商品编号或其图片上传用于其他组，也不得因其他组尚未完成而扣留已完成的组。
- 这种分阶段的组边界不改变现有 WebP 和 350 KB 检查、文件名规则、替代文本规则、清单排序或商品级元数据工作流。

在所有提供的艺术作品图片都已关联后，添加已确认的现有 Shopify Files 图片 `GALLERYOILART1`（`gid://shopify/MediaImage/46140091334896`）和 `GALLERYOLART2`（`gid://shopify/MediaImage/46140091367664`），提交顺序为先 `GALLERYOILART1`、再 `GALLERYOLART2`。通过其文件 ID 将这两张现有图片关联到商品；不要下载或重复上传。不要核验或更正它们在商品媒体列表中的最终位置。保留其现有且已验证的替代文本；只有在实际检查图像且能据此支持合规、专属的替代文本时才更改。

## 核验

变更后，重新读取商品并确认：

- 变体价格符合形状价格表；
- 库存未跟踪，且未提供 SKU 或条码；
- FMQ Metafield 与选定形状一致；例外是形状 `Sanlian` 时，读回的 FMQ 值必须为 `double couplet`；Color 与选定颜色一致；
- SEO 标题和描述均已填写；
- 商品描述是有效的结构化 HTML，且包含规定标题和已核实事实；
- 所有已关联图片均使用所要求的 WebP 文件名，并各自具有专属、连字符分隔且包含场景信息的替代文本；
- `GALLERYOILART1` 和 `GALLERYOLART2` 是从现有的准确主干 Shopify Files 记录关联的，没有重复上传；它们在媒体列表中的位置和顺序不属于核验要求；
- 所有必需的受控标签均存在；
- 商品类型和供应商均准确为 `GALLERYOILART`；
- 商品状态为 `DRAFT` /“草稿”；
- 已确认的商品已记录在 `shopify_all_products.xlsx` 中，包含最终标题、价格和 FMQ 值，且本批次内标题序号没有重复。

图片上传顺序不是最终核验项目。绝不能为了检查或纠正图片顺序而下载 Shopify CDN 图片、比较图片内容、计算感知哈希或调用媒体重新排序操作。

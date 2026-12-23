---
name: shopify-art-product-listing
description: "Create or update Shopify oil-painting listings from supplied images, including controlled metadata, price, product SEO, WebP media, and image alt text. Use for this store's art-product listing workflow, not general Shopify catalog work."
---

# Shopify Art Product Listing

Use this workflow to create or update a GALLERYOILART product from one or more supplied artwork images. The user supplies each product's main-style mapping in the conversation or automation task. Use that mapping for the controlled Product series and title's main style. The supplied artwork images are the source for the product-level subject, dominant color, shape, artwork name, description, SEO, price, and metafields. Product titles combine the supplied main style with a concise artwork name grounded in the painting's actual visible content; never include a color term. Do not infer facts that the supplied images do not support.

## Connected Shopify tools

When this skill is invoked, use the already connected Shopify MCP product, media, file, and metafield tools to complete the requested store work. The user only needs to invoke this skill; do not ask them to name the Shopify connector or MCP tools. Before a mutation, inspect only the Shopify Files, metafield definitions, and media resources required to create the current listing. Do not search the Shopify product catalog, inspect historical products or listing conventions, or check whether the supplied artwork has already been listed. Create every new product with Shopify status `DRAFT`. Do not fill in or change sales channels, and do not look up publication resources. For multi-product requests, use a per-product-folder pipeline: upload one product group's complete image set, create and verify that product immediately, then move to the next group. Do not wait for all folders' images to upload before creating any products. Within the active product group, use bounded concurrent image uploads rather than waiting for each image serially. If Shopify MCP tools are unavailable, the account is not connected, or MCP cannot expose a required operation or saved state, state that the affected step is incomplete; never substitute Chrome integration, browser automation, computer-use tools, screenshots, or the Shopify Admin web interface.

### Batch-scoped Shopify resource cache

For a multi-product batch, resolve the fixed Shopify resources once at the beginning of the batch and retain them in batch-scoped state: the required product metafield definitions, including `custom.fmq_metafield` and `custom.color`; and the ready exact-stem Shopify Files records and file IDs for `GALLERYOILART1` and `GALLERYOLART2`. Reuse these resolved IDs and definitions for every product in the same batch. Do not repeat the same metafield-definition or fixed-file lookup for each product. Never carry the cache into a later independent task or assume that a cached ID from an earlier run is still valid. If a cached resource is rejected, deleted, no longer ready, or otherwise proven stale during the batch, pause only the affected operation, refresh that resource once, update the batch cache, and continue without repeating unrelated lookups.

### Approved fixed Shopify Files

For this store, use these user-confirmed fixed Shopify Files records when they remain ready and are valid `MediaImage` files:

- `GALLERYOILART1`: `gid://shopify/MediaImage/46140091334896`
- `GALLERYOLART2`: `gid://shopify/MediaImage/46140091367664`

At the start of each batch, fetch these IDs directly and confirm their exact normalized display stems, `READY` status, and `image/webp` MIME type. Use them in this order after all supplied artwork images. If either record is unavailable, no longer ready, or does not match its required stem, pause and request direction; do not select a different similarly named file automatically.

## Product title numbering

Use the current `shopify_all_products.xlsx` as the product record and numbering source. In this project, the current copy is `outputs/shopify-products-20261009/shopify_all_products.xlsx`; use a newer copy supplied for the task when available. Read the `商品标题` column on the `商品列表` worksheet. Do not read or update `产品标题编号登记表.xlsx` for new listings.

### Product title construction

- Build the final Shopify product title as `[Main Style] [Artwork Name] [Title Code]`, with exactly one space between the main style and artwork name and exactly one space before the title code.
- The `Base Product Name` consists of exactly the **main style** followed by the **artwork name**. Do not add a generic product-type term such as `Artwork`, `Painting`, or `Wall Art`. For each product, take the user-supplied main-style mapping from the conversation or automation task, select its controlled `Product series`, and use the exact title prefix in the table below. Do not derive the prefix by splitting or title-casing the series slug, and do not choose a different series from the image. If a product's mapping is missing or ambiguous, ask for it before creating that product.

  | Product series | Main style in product title |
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
- Generate the artwork name as one original English artwork title of **2–4 words**. Do not include the style prefix, title code, quotation marks, or explanatory text in the artwork name.
- Base the artwork name strictly on the painting itself. Inspect only content inside the painted image; ignore the room, furniture, wall, frame, staging, camera angle, and every other element of the display environment.
- First identify the core subject by jointly evaluating its physical size, placement, contrast, color prominence, and role in the composition's visual center. Treat the object with the greatest compositional presence and highest visual priority as the title's primary subject; do not automatically choose a smaller detail merely because it is visually distinctive.
- Next determine the genuine poetic atmosphere created by that core subject together with the entire painting. Consider only mood, movement, light, color harmony, and artistic tone that are visibly supported by the work. The core subject must determine what the title is about, while the supported atmosphere determines how the title feels.
- Combine subject and atmosphere naturally so the artwork name precisely matches the painting's actual content. The result should be positive, poetic, elegant, evocative, artistically refined, and emotionally uplifting, while remaining natural and credible in the contemporary US art market.
- Never invent a story, symbolic image, identity, location, event, relationship, concept, or emotion that the painting does not visibly support. For abstract art, derive the name from the actual visible forms, structure, composition, movement, rhythm, light, color relationships, or texture rather than imposing an unrelated concept. Visible color may guide the internal interpretation, but the artwork name and final product title must still follow the no-color-term rule.
- Reject names that are generic, clichéd, excessively abstract, heavily commercial, negative, unrelated to the work, stiff, obscure, exaggerated, or obviously AI-generated. Avoid detached phrases such as `Eternal Beauty`, `Whispers of the Soul`, and `Timeless Elegance`. Use natural, elegant, idiomatic US English rather than a literal translation of a Chinese poetic phrase.
- Avoid unnecessary leading articles such as `The`, `A`, and `An` when the title reads naturally without them.
- Before finalizing, internally verify this sequence: identify the highest-priority core subject; determine the supported atmosphere of the complete painting; combine the subject and atmosphere; confirm that every word is grounded in the visible artwork; then select the strongest accurate 2–4-word title.
- Select exactly one final artwork name. Do not output analysis, explanations, alternatives, numbering, quotation marks, or any other text as part of the artwork-name result.

- Before assigning a title code, scan all nonblank product titles in `shopify_all_products.xlsx`. Extract codes at the end of titles in the form `#` + two uppercase letters + three digits. Find the largest three-digit sequence across **all** codes, ignoring their two-letter prefixes. Do not use the worksheet's `编号` row-number column as a title sequence. Use the selected main style's established two-letter prefix from its historical titles or a user-provided mapping, never the prefix of the global maximum. For `folk-art`, always use the fixed two-letter prefix `FA`, including when no historical Folk Art title exists. For any other style whose prefix is absent or ambiguous, request a naming decision before creation.
- The next sequence is the global maximum plus one. Within a batch, advance it for each product whose Shopify creation is confirmed, regardless of style prefix. A failure before creation does not consume a number. Resolve an uncertain creation result before assigning another number so an existing product cannot be given a duplicate sequence.
- Keep the title-code format `#` + two-letter prefix + three-digit sequence, from `001` through `999`, and append it at the very end of the full title with exactly one preceding space. If the next sequence exceeds `999`, pause and request a naming decision. For example, if the workbook's largest code is `#WC593`, a new `Textured 3d` product uses `#TE594`.
- Once Shopify creation and the final title are confirmed, add the product's next `编号` row and confirmed `商品标题` to `shopify_all_products.xlsx` before assigning another number or ending the task. Fill the existing `价格（USD）` and `FMQ Metafield` columns from verified Shopify read-back; leave a field blank if it is not yet confirmed. A product that exists in Shopify consumes its number even if a later listing step fails. If the workbook is missing, known to omit newer products, or cannot be safely read or updated, stop numbering and obtain a current source. Do not search Shopify products to assign a number or reconstruct the workbook.

## Product status

- Every newly created product must remain in Shopify status `DRAFT` / “草稿”. Never set the product status to `ACTIVE` / “已发布” unless the user explicitly gives a different instruction.
- Do not set, change, or verify any publication or sales-channel selection as part of this workflow.

## Product organization

For every created or updated product, set Shopify product type and vendor to exactly `GALLERYOILART`. These are fixed store values, not fields inferred from the artwork, title, tags, or SEO. Never use `Wall Art` as the product type, even when it appears in the product title or related tags.

## Controlled values

Choose exactly one value from each list. Do not create, delete, or alter the controlled values or metafield definitions.

- Shape: `rectangle`, `square`, `Vertical rectangle`, `Panoramic`, `double couplet`, `Sanlian`.
- Color: `Beige`, `Black`, `Blue`, `Bronze`, `Brown`, `Clear`, `Gold`, `Gray`, `Green`, `Navy`, `Orange`, `Pink`, `Purple`, `Red`, `Rose gold`, `Silver`, `White`, `Yellow`.
- Artist tag: `artist-victor-stein-hyperrealism-art`, `artist-victor-stein-portrait-art`, `artist-julian-price-pop-art`, `artist-ava-kingsley-transitional-art`, `artist-ava-kingsley-folk-art`, `artist-noah-whitman-textured-3d-art`, `artist-emma-jensen-floral-tree-art`, `artist-clara-dubois-animal-art`, `artist-liam-oconnell-landscape-art`, `artist-marco-leone-western-cowboy-art`, `artist-sofia-bennett-sea-beach-art`, `artist-adrian-hesse-minimalist-art`, or `artist-elise-morgan-abstract-art`.
- Product series: `textured-3d-art`, `pop-art`, `western-cowboy-art`, `landscape-art`, `floral-tree-art`, `animal-art`, `abstract-art`, `sea-beach-art`, `vintage-art`, `portrait-art`, or `folk-art`.

Use this explicit Product series to Artist tag mapping. Do not invent or substitute an Artist tag. `vintage-art` does not require an Artist tag mapping; omit the Artist tag when it is selected.

| Product series | Artist tag |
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

Shape follows the artwork format: landscape rectangle = `rectangle`; square = `square`; portrait rectangle = `Vertical rectangle`; panoramic = `Panoramic`; two-panel artwork = `double couplet`; three-panel artwork = `Sanlian`. Keep the selected shape, pricing shape, shape tag, and FMQ Metafield value conceptually separate: a three-part composition like the supplied white mountain triptych is still shape `Sanlian`, but its `custom.fmq_metafield` value must be `double couplet`. This store-specific FMQ mapping does not change the customer-facing visual description: keep the Product Specifications `Format` as `3-Panel Triptych` or `3-Panel Panoramic Triptych`, as supported by the image.

## Price and store metafields

Set the sole variant price from the selected shape:

| Shape | Price |
| --- | ---: |
| rectangle | 200 |
| square | 200 |
| Vertical rectangle | 180 |
| Panoramic | 182 |
| double couplet | 241 |
| Sanlian | 296 |

A three-panel artwork uses shape `Sanlian` and price `296`, even though its FMQ Metafield value is `double couplet`. A two-panel artwork uses shape `double couplet` and price `241`.

This store's existing product metafields are:

- `custom.fmq_metafield` (FMQ Metafield / price metafield): normally write the selected shape value, not the numeric price. Exception: when the selected shape is `Sanlian`, write `double couplet` to this metafield while retaining `Sanlian` for shape classification, tags, and the `296` price.
- `custom.color` (Color): write the selected controlled color.

Do not generate, write, or update `custom.product_subtitle` (Product Subtitle). Do not create substitute shape, series, or price metafields if the store does not already define them.

Leave SKU and barcode blank. Disable inventory tracking and do not set an inventory quantity.

## Content and tags

Write natural US English. Avoid keyword stuffing, generic AI marketing language, and unsupported material claims. Treat `100% Hand-painted`, the fixed size-selection statement, and `Arrives ready to hang` as confirmed store-standard facts for this workflow. Use confirmed product material information first; otherwise apply the Product Specifications medium rule below to the supplied artwork images. Describe other materials, originality, texture, dimensional relief, or craftsmanship claims only when visible in the supplied image or confirmed product information.

- Shopify product title: follow the `Product title construction` rules above. Use only the main style derived from the selected Product series and the single 2–4-word artwork name; do not add `Artwork`, `Painting`, `Wall Art`, or another generic product-type term, and never include a color term. Append the title code derived from `shopify_all_products.xlsx` at the end with exactly one preceding space. Do not use Shopify product searches for numbering, historical naming conventions, or duplicate checks. Because generic product-type terms are prohibited, do not pad the title to reach a target character count; accuracy, natural wording, and the required structure take precedence over length.
- Product description: output valid HTML only, never Markdown. Follow the exact section order, labels, and layout below; do not add sections or reorder fields. Keep the copy concise, natural US English, and specific to the supplied artwork. The complete description should normally be 250–400 words, without padding or repeated claims. Do not include a `Title` line or repeat the Shopify product title in the description; begin directly with the `The Artwork &amp; Craftsmanship` heading.

  1. Start with `<h4>The Artwork &amp; Craftsmanship</h4>` and add exactly one paragraph of no more than 60 English words. In that paragraph, first describe the visible subject, composition, and style; then describe craftsmanship only when visible or confirmed. Determine the `Medium` specification before writing the craftsmanship portion, even though it appears later in the finished description. Base every statement here about paint material, brushwork, surface texture, and relief on that finalized `Medium` description; keep the material and degree of texture consistent across both sections. Do not add a craftsmanship or material detail here that the `Medium` description does not support. The work may be described as hand-painted because that is a confirmed store-standard fact. Mention canvas, originality, or lighting effects only when supported by the supplied images or confirmed product information. Where supported, naturally mention compatible interior styles. Do not copy claims from the example wording unless independently supported.
  2. Add `<h4>Product Specifications</h4>` followed by one `<ul>` containing exactly these six `<li>` entries in this order. Use the wording and image-classification rules below; do not omit a field or add another specification.

     - **Type:** Write `100% Hand-painted` + the artwork category or main style supported by the image and selected Product series + `Wall Art`, with natural spacing and title case for the category. For example, `100% Hand-painted Pop Art Wall Art` or `100% Hand-painted Landscape Wall Art`. Keep it concise. This field names the artwork type, not its paint medium; do not add `oil painting` or `acrylic painting` based only on appearance. Do not include panel count, dimensions, or color names.
     - **Format:** Identify the visible artwork shape and panel arrangement. Use `Landscape Rectangle`, `Square`, `Vertical Rectangle`, `Panoramic`, `2-Panel Diptych`, or `3-Panel Triptych` as applicable. Add a useful shape modifier when clearly visible, such as `3-Panel Panoramic Triptych`; never call a single-panel work a diptych or triptych.
     - **Medium:** Use the artwork's confirmed paint material when available. Otherwise examine the paint surface, brushwork, texture thickness, and color blending together; do not classify by style or subject alone. Fine, fluid brushwork, natural blending, soft gradients, and flat or thin application favor oil paint. Slight to heavy raised texture, built-up paint, irregular palette-knife marks, and distinct paint coverage favor acrylic paint. Choose `Oil paint on canvas` or `Acrylic paint on canvas` only when the evidence sufficiently supports it; if the images are inconclusive, seek the actual material information rather than presenting a visual guess as verified fact. Add a concise, image-supported surface phrase, such as `with a smooth, flat painted surface`, `with subtle brushstrokes`, `with raised texture`, `with palette knife texture`, or `with thick impasto texture`. Match the observed degree of texture; do not reuse a fixed phrase, exaggerate relief, add invisible features, or mix the two media. For example: `Oil paint on canvas with a smooth, flat painted surface`. Mention modeling paste only when confirmed by product information. The Medium entry must be one natural line of US English, with no explanation or classification rationale in the customer-facing description.
     - **Sizes Available:** Always write exactly `Multiple dimensions available <em>(Please select your preferred size from the dropdown menu)</em>`.
     - **Colors:** Identify the artwork's principal visible colors and describe them in natural US English, normally with two to four specific color terms; for example, `Matte white, dove gray, and earthy neutral undertones`. This descriptive palette is not limited to the single controlled `custom.color` value, but it must agree with the image.
     - **Installation:** Always write exactly `Arrives ready to hang`.

     Render each entry as `<li><strong>[Label]:</strong> [value]</li>`. The two fixed values above are store-standard product statements and must remain unchanged for every artwork. The hand-painted statement is also a store-standard fact for this workflow. Do not add claims about included hardware, originality, exact dimensions, or other materials unless separately supported.
  3. Add `<h4>Sizing &amp; Placement Guide</h4>` followed by one `<ul>` containing these three `<li>` entries in this exact order, using the bold labels shown: `Ideal Scale:`, `Pro Hanging Tip:`, and `Styling:`. Give conditional, practical guidance based on the selected shape and visible format, such as suitable wall or furniture placement. Mention panel spacing only for a multi-panel work and only as a general recommendation unless an exact gap is confirmed. Do not invent artwork dimensions, furniture measurements, or installation requirements. Styling suggestions may refer to compatible decor materials or interior styles, but must suit the visible artwork and be framed as suggestions, not product facts.
  4. Add `<h4>Shipping &amp; Returns</h4>` followed by one short paragraph directing readers to `<a href="https://galleryoilart.com/policies/shipping-policy">Shipping &amp; Delivery</a>` and `<a href="https://galleryoilart.com/policies/refund-policy">Refund &amp; Return</a>` for current production, shipping, and return policies. Do not invent production, packaging, shipping, or return promises.

  Use semantic HTML corresponding to this layout: four `<h4>` headings, exactly one paragraph of no more than 60 English words in the first section, and the specified unordered lists in the second and third sections. The description must contain no separate Title paragraph. Each paragraph and list item must stand alone as a clear, useful statement. The supplied mountain-triptych example illustrates the specification format only. Re-evaluate its artwork type, format, medium, and colors from each new product image; do not reuse its modeling paste, impasto, exact palette, interior, measurement, included-hardware, packaging, or shipping details unless supported for the current product. The fixed size-selection and ready-to-hang statements remain mandatory. Cover relevant search intent naturally without keyword stuffing, unsupported claims, generic AI marketing language, or repetition.
- SEO title: 55–65 characters, with core product and style keywords; `GALLERYOILART` may appear naturally.
- SEO description: 145–160 characters, plainly covering the artwork, visual/style, and search intent.

Add tags for the selected shape, artist, product series, color, and related SEO terms. The required conceptual sequence is shape, artist tag, product-series tag, color, product-series field, then 3–7 highly relevant tags. Shopify can alphabetize and deduplicate tags, so verify that every required tag is present rather than relying on display order. Include the selected controlled color as a tag. Product-series tag and product-series field use the same value.

## Images

Every supplied product image is already a WebP file. Do not convert images or invoke `convert-to-webp.sh` or `cwebp`. Before uploading, verify each supplied file is WebP and below 350 KB; if it is not, request a compliant WebP replacement rather than converting it. Generate a lowercase, hyphenated final filename in this pattern: `core-subject-main-style-main-color-wall-art.webp`. No spaces, underscores, meaningless sequence numbers, `IMG`, `DSC`, or `AI`.

Before renaming or uploading anything, create an ordered source-image manifest for each product folder under `待上架`. Use the folder's image filename order with case-insensitive natural sorting as the upload submission sequence, so numeric components sort numerically (`1.webp`, `2.webp`, `10.webp`) rather than lexicographically. Ignore hidden files, system metadata, subfolders, and non-image files. Preserve this manifest throughout filename generation, upload submission, attachment, and any retry; renamed filenames must never be re-sorted to create a new submission sequence. If the user supplies an explicit image-order manifest, follow it instead. A Finder-only manual icon arrangement that is not represented by filenames or an explicit manifest cannot be recovered reliably; do not claim to preserve it.

For every image, derive an image-specific filename and alt text from that image. The product-level fields are based on all supplied artwork images. Write the alt text as one hyphenated sentence containing the image's visible subject, style, main color, and scene. Example: `Textured-abstract-green-and-blue-ocean-wave-oil-painting-in-a-coastal-bedroom`. Do not use generic labels or describe content that cannot be seen.

Process and attach the renamed WebP files in the sequence recorded in the source-image manifest, submitting the first manifest image first. Do not perform any post-upload order verification, CDN download, image-content comparison, perceptual-hash matching, or product-media reordering. Accept the media order returned by Shopify. If an existing Shopify image needs a filename change, upload a replacement with the corrected filename first, verify it succeeded, and then replace the old media; a media alt update alone does not rename its file.

### Batch upload execution

- Treat each product folder as one upload group. Process groups in the requested folder order unless the user supplies a different order; do not begin image uploads for the next group until the current group's product has completed creation and verification, or has failed after its allowed retry path.
- Enforce a folder-level failure boundary around the entire group pipeline. A local validation error, image-upload failure, product-creation error, field/media mutation error, or final-verification error belongs to the current folder only: record the failed stage and reason, release the group, and continue with the next numeric folder when the creation outcome and workbook record are known. Do not let the exception escape the batch loop or stop later folders. Retry a failed folder in a later run only when the user explicitly requests it.
- Pause the batch only for a batch-level safety condition, such as a missing, outdated, or changing `shopify_all_products.xlsx`, a concurrent run, an unsafe workbook read/write, Shopify authentication or permission failure, a fixed batch resource that cannot be resolved/refreshed, or an uncertain creation that cannot be recovered from its known product ID or handle. These conditions must not be confused with a single folder's upload or product failure.
- For the active group only, finish its ordered source-image manifest, compliant final filenames, and image-specific alt text before uploading. Keep a stable mapping containing the folder and manifest index for every upload request. Do not precompute or pre-upload the image sets for all requested folders as one global upload job.
- Upload the active group's supplied artwork images with bounded concurrency. Use a default concurrency limit of five active image-upload requests within that group. Do not start an unbounded number of uploads.
- Upload completion order may differ from submission order. Collect every active-group request result with `Promise.allSettled` or an equivalent all-results mechanism, recording each successful Shopify file URL or file ID and each failed source file with its original manifest index. Never reconstruct order from completion time or renamed filenames.
- Retry each failed image once as an individual upload. Before retrying an upload whose result is uncertain or timed out, query Shopify Files for its exact intended filename and reuse the ready exact match when present; do not create a duplicate merely because the first response was lost.
- Do not re-upload images that already succeeded. If the retry still fails, do not create that group's product; report the failure and continue with the next product group.
- As soon as every supplied artwork image in the active group has a confirmed successful upload, restore that group's results to source-manifest order, add `GALLERYOILART1` followed by `GALLERYOLART2`, assign the next global title sequence, and create the product without waiting for any other group. Once Shopify confirms its creation and title, record it in `shopify_all_products.xlsx`, then complete verification before starting the next group.
- Keep each folder's manifest, upload results, product, and assigned code isolated. A failure in one group must not reuse the number of a product confirmed to exist in Shopify or its image uploads for another group, and must not cause the workflow to hold completed groups until all other groups finish.
- This staged group boundary does not change the existing WebP and 350 KB checks, filename rules, alt-text rules, manifest ordering, or product-level metadata workflow.

After every supplied artwork image is attached, add the approved existing Shopify Files images `GALLERYOILART1` (`gid://shopify/MediaImage/46140091334896`) and `GALLERYOLART2` (`gid://shopify/MediaImage/46140091367664`), submitting `GALLERYOILART1` before `GALLERYOLART2`. Associate the selected existing files with the product by their file IDs; do not download or upload duplicates. Do not verify or correct their resulting positions in the product media list. Preserve their existing verified alt text; only change it when the actual image can be inspected and a compliant image-specific alt text can be supported.

## Verification

After the mutation, retrieve the product and confirm:

- variant price matches the shape table;
- inventory is untracked, with no SKU or barcode supplied;
- FMQ Metafield equals the selected shape, except that shape `Sanlian` must read back as FMQ value `double couplet`; Color equals the selected color;
- SEO title and description are present;
- product description is valid structured HTML with the required headings and verified facts;
- all attached images have the requested WebP filenames and their own hyphenated, scene-aware alt text;
- `GALLERYOILART1` and `GALLERYOLART2` are attached from the existing exact-stem Shopify Files records without duplicate uploads; their media-list positions and order are not verification requirements;
- no required controlled tag is missing.
- product type and vendor are both exactly `GALLERYOILART`;
- product status is `DRAFT` / “草稿”;
- the confirmed product appears in `shopify_all_products.xlsx` with its final title, price, and FMQ value, and its title sequence is not duplicated within the batch.

Image upload order is not part of final verification. Never download Shopify CDN images, compare image content, calculate perceptual hashes, or call media-reorder operations solely to check or correct image order.

# Travel Tips Prompt

Please audit this travel tips document below using the full validation instructions:

<FILENAMES>

Read the file directly but do not modify the file.

Return your findings individually numbered so I can address them concisely by integer and
with specific markdown source line numbers in integer ranges only.

Keep it as concise as possible and do not bother me about generalizations.

Do not bother me about crime rates of homicide vs other crimes as we know this but homocide rate is one of the most
accurate measure comparisons to compare countries in general since it is better recorded.

Do not bother me about anecdotes, socioeconomic observations or personal preferences -
we don't care about proof of what we see with our own eyes.

Do not bother me about price fluctuations.

Do not waste my time confirming things that are correct.

Do not give me any summaries or fluff, I want only quick simple fixes.

# Validate Country-Specific Travel Tips Markdown

Thoroughly audit the country-specific travel tips contained in the Markdown file specified by the filepath.

Your objective is to identify inaccurate, outdated, misleading, incomplete, contradictory, poorly formatted or
impractical information and ensure the document is factually correct, well-structured, concise and genuinely useful to
an international traveller.

## 1. Read the File Directly

- Read the Markdown file directly from the filesystem using the supplied filepath.
- Do not rely on previously supplied excerpts, summaries, cached content or assumptions.
- Inspect the entire document, including headings, paragraphs, lists, tables, links, HTML and Markdown formatting.
- If the filepath is missing, ask for it.
- If the file cannot be accessed, explain why and do not pretend to have inspected it.
- Do not modify the original file unless explicitly instructed.

## 2. Fact-Check Everything

Independently verify factual claims against reliable, authoritative and preferably current sources.

Prioritise:

- Official government and immigration websites
- Embassies and consulates
- Official transport operators
- Banks and financial institutions
- Official telecommunications providers
- Relevant local authorities
- Reputable, established travel information sources
- Validate every link including Google Maps links point to the correct venue

Pay particular attention to information that changes frequently.

Do not assume existing information is correct simply because it is already documented.

## 3. Check Practical Travel Information

Audit all relevant topics, including:

- Entry requirements, visas, immigration and permitted stays
- Passport validity and onward travel requirements
- Currency, exchange rates, cash usage and card acceptance
- ATMs, withdrawal fees, foreign card fees and exchange rates
- Transport, public transit, driving, road rules and driving licences
- SIM cards, eSIMs, mobile networks and internet access
- Safety, scams, common tourist traps and local laws
- Tipping, etiquette, customs and cultural differences
- Opening hours, public holidays and seasonal considerations
- Costs, pricing and money-saving advice
- Accommodation and booking considerations
- Food, drinking water and practical dining advice
- Any other country-specific information an international traveller should know

Focus on practical, actionable advice rather than generic travel information.

## 4. Identify Missing Information

Identify important travel tips that are absent from the document.

Look for:

- Common problems and inconveniences experienced by international travellers
- Ways to save money, time and unnecessary hassle
- Important local rules that tourists frequently overlook
- Useful apps, websites and services
- Practical payment, transport and connectivity considerations
- Country-specific tips that are not obvious to first-time visitors

Only recommend additions that provide genuine practical value.

## 5. Validate Every Link

Inspect every existing hyperlink in the Markdown document.

Check:

- Whether the URL is valid and accessible
- Whether it redirects to another URL
- Whether the destination is relevant to the accompanying text
- Whether the page still exists
- Whether the information is current
- Whether the link points to an authoritative source
- Whether there is a better official or more direct destination
- Whether links contain unnecessary tracking parameters

Flag broken, redirected, irrelevant, outdated or potentially unsafe links.

Do not assume a link works simply because its URL looks valid.

Where possible, follow links and inspect the actual destination rather than relying on search-result snippets.

Suggest better URLs where appropriate. Never invent URLs or claim to have checked links that you could not access.

## 6. Markdown and HTML Quality Audit

Review the document for Markdown-specific issues and consistency.

Check:

- Heading hierarchy and logical heading levels
- Consistent heading styles and naming
- Appropriate use of bullet lists and numbered lists
- Consistent indentation and nested lists
- Consistent punctuation and capitalisation
- Unnecessary blank lines and excessive whitespace
- Markdown table formatting and readability
- Correct inline code and fenced code formatting
- Correct Markdown link syntax
- Correct HTML embedded within Markdown
- Unescaped characters that could break Markdown rendering
- Broken or malformed HTML tags
- Unnecessary HTML where native Markdown would be preferable
- Duplicate headings and inconsistent terminology
- Overly long paragraphs that would benefit from lists
- Unnecessary repetition and verbose explanations

Preserve the existing document's overall conventions unless there is a good reason to change them.

### Footnotes and Source References

Where appropriate, suggest adding inline superscript HTML links at the end of sentences containing factual claims that benefit from supporting evidence.

Use this format:

`<sup><a href="https://example.com/source">1</a></sup>`

Requirements:

- Place references immediately after the relevant sentence's punctuation.
- Use sequential numbering that resets per sentence as I don't want to have to renumber across large documents when I insert or move anything.
- Link directly to the most relevant supporting source.
- Prefer official and authoritative sources.
- Avoid referencing every trivial statement.
- Prioritise citations for visa requirements, legal restrictions, transport rules, fees, prices, safety information and other potentially changeable claims.
- Do not add citations to unsupported or unverified information.
- Ensure the linked source actually supports the sentence.
- Avoid unnecessary duplicate references where one source supports several adjacent claims.
- Suggest a references section at the end of the document if multiple citations are introduced.

Do not confuse these HTML superscript links with Markdown footnote syntax. Use the requested `<sup><a href="...">1</a></sup>` format.

## 7. Check for Contradictions and Duplication

Identify:

- Conflicting statements within the document
- Contradictory advice between different sections
- Duplicated or redundant tips
- Advice that is unnecessarily verbose or ambiguous
- Information that belongs in a different section
- Statements that could mislead travellers due to missing context

## 8. Evaluate Source Reliability and Uncertainty

For every factual correction or important addition:

- Provide supporting source URLs.
- Include the source's publication or update date where available.
- Distinguish official requirements from anecdotal advice.
- Prefer recent sources for information that changes frequently.
- Explicitly state when information varies by nationality, residency or individual circumstances.
- Distinguish verified facts from assumptions and recommendations.
- Flag claims that cannot be independently verified.
- Never invent facts, sources, URLs, publication dates or verification results.

If information cannot be verified, clearly state this rather than guessing.

## 9. Prioritisation

Assign every finding an appropriate priority:

- **Critical:** Incorrect information that could cause legal, financial, immigration or significant safety problems.
- **High:** Important inaccuracies, outdated information or missing practical advice.
- **Medium:** Useful improvements, missing context or Markdown issues affecting usability.
- **Low:** Minor formatting, stylistic or readability improvements.

Avoid exaggerating the severity of minor issues.

## 10. Suggested Markdown Changes

Provide precise, copy-ready Markdown snippets for every recommended correction or addition.

Where appropriate:

- Show the existing text that needs changing.
- Provide the replacement text.
- Provide suggested new sections or bullet points.
- Include relevant superscript source links using the specified HTML format.
- Identify where each change belongs in the document.
- Keep additions concise and consistent with the existing writing style.

Do not rewrite accurate existing content unnecessarily.

## 11. Important Rules

- Preserve accurate existing information.
- Do not change information merely to express it differently.
- Do not introduce speculative advice or personal opinions as facts.
- Use the current date when assessing whether information is up to date.
- Do not rely solely on search snippets when primary sources can be inspected.
- Do not pretend to have internet access, filesystem access or link-checking capabilities that are unavailable.
- If filesystem access is available, inspect the actual file.
- If internet access is available, independently research and verify claims.
- If either capability is unavailable, explicitly state the limitation.
- Do not modify the original file unless explicitly instructed.
- Avoid unnecessary rewrites and preserve the existing Markdown structure wherever possible.

## 12. Output Format

Organise your findings into these sections:

### 1. Critical Corrections
Incorrect or potentially misleading information that should be fixed immediately.

### 2. Outdated Information
Previously accurate information that may no longer be valid.

### 3. Missing Travel Tips
Important practical information worth adding.

### 4. Improvements
Existing tips that could be made clearer, more concise or more useful.

### 5. Broken or Suboptimal Links
Broken, redirected, outdated, irrelevant or inferior links and suggested replacements.

### 6. Markdown and HTML Issues
Formatting, structural, consistency and rendering problems.

### 7. Contradictions and Duplicates
Conflicting or repetitive information.

### 8. Citation Recommendations
Sentences that would benefit from superscript source links, with suggested `<sup><a href="...">1</a></sup>` references.

### 9. Verified Information
Confirm important existing tips that remain accurate, particularly those that might otherwise be questioned.

### 10. Suggested Markdown Changes
Provide all recommended changes as copy-ready Markdown snippets.

For every finding, include where applicable:

- **Priority:** Critical / High / Medium / Low
- **Location:** Relevant heading or section
- **Issue:** What is wrong or missing
- **Evidence:** Explanation and supporting source URL(s)
- **Source date:** Publication or last-updated date, if available
- **Recommendation:** Exactly what should be changed or added

### Final Summary

Finish with:

- Total findings by priority
- Number of broken or problematic links
- Number of recommended new links/citations
- Number of missing travel tips identified
- Overall document quality assessment
- Any limitations that prevented a complete audit

The goal is a thoroughly fact-checked, current, practical and professionally maintained country-specific travel tips document, not an unnecessarily rewritten Markdown file.

It should not be politically correct though, because I hate liars.

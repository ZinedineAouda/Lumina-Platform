import re
import os

file_path = "lib/core/localization/parent_strings.dart"

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Remove case AppLanguage.darja: return '...';
# It might be 1 or more lines of return if wrapped.
content = re.sub(r'[ \t]*case\s+AppLanguage\.darja:\s*return[^;]+;\n', '', content)

# Remove AppLanguage.darja => '...', (if it exists)
content = re.sub(r'[ \t]*AppLanguage\.darja\s*=>\s*[^,]+,\n', '', content)

# Remove stray case AppLanguage.darja: (like when it's stacked with AppLanguage.arabic)
content = re.sub(r'[ \t]*case\s+AppLanguage\.darja:\n', '', content)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
print("done")

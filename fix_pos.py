import re

with open(r'D:\Project\wovzostore\mobile\wovzo_mobile\lib\features\pos\presentation\screens\pos_screen.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# Replace "return Row(" with "return LayoutBuilder(builder: (context, constraints) { final isDesktop = constraints.maxWidth > 600; final leftPanel = "
# Actually, let's just do a regex replace to construct the LayoutBuilder.

# Find the start of the Row:
pattern = r"return Row\(\s*children: \[\s*// Left Panel: Catalog Product Search & Selection\s*Expanded\(\s*flex: 3,\s*child: (Column\(.*?\)),\s*\),\s*const VerticalDivider\(width: 1\),\s*// Right Panel: Active POS Cart & Bill Summary\s*Expanded\(\s*flex: 2,\s*child: (Container\(.*?\)),\s*\),\s*\],\s*\);"

match = re.search(pattern, content, re.DOTALL)
if match:
    left_panel = match.group(1)
    right_panel = match.group(2)
    
    new_code = f'''return LayoutBuilder(
              builder: (context, constraints) {{
                final isDesktop = constraints.maxWidth > 600;
                final leftPanel = {left_panel};
                final rightPanel = {right_panel};

                if (!isDesktop) {{
                  return Column(
                    children: [
                      Expanded(flex: 5, child: leftPanel),
                      const Divider(height: 1, thickness: 2),
                      Expanded(flex: 6, child: rightPanel),
                    ],
                  );
                }}

                return Row(
                  children: [
                    Expanded(flex: 3, child: leftPanel),
                    const VerticalDivider(width: 1),
                    Expanded(flex: 2, child: rightPanel),
                  ],
                );
              }},
            );'''
    content = content.replace(match.group(0), new_code)
    
    with open(r'D:\Project\wovzostore\mobile\wovzo_mobile\lib\features\pos\presentation\screens\pos_screen.dart', 'w', encoding='utf-8') as f:
        f.write(content)
    print("Success")
else:
    print("Pattern not found!")

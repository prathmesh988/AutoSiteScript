#!/usr/bin/env bash

set -euo pipefail

# Check for required arguments
if [ "$#" -ne 4 ]; then
    echo "Usage: $0 <prompt_file> <domain> <template_image_url> <output_dir>"
    exit 1
fi

PROMPT_FILE="$1"
DOMAIN="$2"
TEMPLATE_IMAGE="$3"
OUTPUT_DIR="$4"

# Validate prompt file (Get absolute path before we 'cd')
if [[ ! -f "$PROMPT_FILE" ]]; then
    echo "Error: Prompt file not found: $PROMPT_FILE"
    exit 1
fi
PROMPT_PATH=$(realpath "$PROMPT_FILE")

# Create output directory
mkdir -p "$OUTPUT_DIR"
# Convert to absolute path to avoid confusion
ABS_OUTPUT_DIR=$(realpath "$OUTPUT_DIR")

# Page mapping
PAGES=(
    "Home:index.html"
    "About:about.html"
    "Services:services.html"
    "Gallery:gallery.html"
    "Testimonials:testimonials.html"
    "Contact:contact.html"
)

BASE_PROMPT="$(cat "$PROMPT_PATH")"

NAV_CONTEXT="
Navigation Links (Internal):
- Home: index.html
- About: about.html
- Services: services.html
- Gallery: gallery.html
- Testimonials: testimonials.html
- Contact: contact.html
"

# --- CHANGE: Move into the output directory ---
# This ensures that if 'agy' creates files automatically, 
# they land in the correct folder.
cd "$ABS_OUTPUT_DIR"

for PAGE in "${PAGES[@]}"; do
    PAGE_NAME="${PAGE%%:*}"
    FILE_NAME="${PAGE##*:}"

    echo "------------------------------------------"
    echo "🚀 Generating $PAGE_NAME -> $FILE_NAME..."

    PROMPT="
$BASE_PROMPT

---
CONTEXT:
Domain: $DOMAIN
Reference Image: $TEMPLATE_IMAGE
Current Page to Generate: $PAGE_NAME

$NAV_CONTEXT

STRICT REQUIREMENTS:
1. Output ONLY the raw HTML code.
2. DO NOT use markdown code blocks (no \`\`\`html).
3. Use Tailwind CSS for styling.
4. Use GSAP and ScrollTrigger for animations.
5. ENSURE CONSISTENCY: The Header, Navigation, and Footer MUST be identical to other pages in the $DOMAIN brand.
6. Responsive design is mandatory.
7. Use high-quality placeholder images from Unsplash (https://images.unsplash.com/...) related to $DOMAIN.
"

    # We run agy inside the directory. 
    # We use a temporary file to handle the sed cleaning 
    # to avoid empty files if agy writes directly to stdout.
    echo "$PROMPT" | agy | sed '/^```/d' > "$FILE_NAME"

    echo "✅ Done: $FILE_NAME"
done

echo ""
echo "✨ Website generated successfully in: $ABS_OUTPUT_DIR"
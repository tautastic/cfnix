# Writes one PrusaSlicer filament preset per Spoolman filament, so Spoolman is
# the only place a filament's settings are edited. A preset is the material's
# stock values (materials.nix), then what Spoolman holds, then each extra field
# of the filament that is named like a key the preset already has. Other extra
# fields are for reading in Spoolman only.

api=http://127.0.0.1:7912/api/v1
dir=${XDG_CONFIG_HOME:-$HOME/.config}/PrusaSlicer/filament
header='# written by spoolman-sync from Spoolman; edit the filament there'
# Extra fields Spoolman gets, so they can be filled in its web UI, in the order it
# shows them. The first_layer_temperature, filament_max_volumetric_speed,
# min_print_speed and filament_retract_speed fields set a PrusaSlicer key; the
# others are only for reading.
extras=(
  type
  nozzle_range bed_range first_layer_temperature
  filament_max_volumetric_speed min_print_speed filament_retract_speed k_value
  drying print_notes
  td_value gtin retailer_link maker_link
)

fail() { echo "spoolman-sync: $1" >&2; exit 1; }

order=0
for key in "${extras[@]}"; do
  order=$((order + 1))
  curl -sf --max-time 5 -X POST "$api/field/filament/$key" \
    -H 'content-type: application/json' \
    -d "{\"name\": \"$key\", \"field_type\": \"text\", \"order\": $order}" >/dev/null ||
    fail "Spoolman at $api did not accept the field $key"
done

filaments=$(curl -sf --max-time 5 "$api/filament") || fail "cannot read the filaments from $api"

jq -r --slurpfile m "$MATERIALS_JSON" '
  .[] | select($m[0][.material] == null or .settings_extruder_temp == null or .settings_bed_temp == null) |
  "spoolman-sync: skipping \(.name), it needs a material with defaults and both temperatures"
' <<<"$filaments" >&2

# All presets are built before any is written or removed, so a failure here
# leaves the last synced presets as they are. The output is "name NUL file text
# NUL" per filament.
presets=$(mktemp)
trap 'rm -f "$presets"' EXIT
jq -j --slurpfile m "$MATERIALS_JSON" --arg header "$header" '
  def text: if . == null then null else . + 0 | tostring end;
  .[] | select($m[0][.material] != null and .settings_extruder_temp != null and .settings_bed_temp != null) |
  ($m[0][.material]
    + ({
        filament_vendor: .vendor.name,
        filament_type: .material,
        filament_colour: (.color_hex | if . then "#" + . end),
        filament_density: (.density | text),
        filament_diameter: (.diameter | text),
        filament_cost: (.price | text),
        temperature: (.settings_extruder_temp | text),
        first_layer_temperature: (.settings_extruder_temp | text),
        bed_temperature: (.settings_bed_temp | text),
        first_layer_bed_temperature: (.settings_bed_temp | text)
      } | with_entries(select(.value != null)))) as $preset |
  ([.vendor.name, .name] | map(select(. != null)) | join(" ") | gsub("/"; "-")),
  "\u0000",
  ($preset
    + ((.extra // {}) | map_values(fromjson)
       | with_entries(select(.value != "" and (.key as $k | $preset | has($k)))))
    | to_entries | sort_by(.key) | map("\(.key) = \(.value)\n") | $header + "\n" + add),
  "\u0000"
' <<<"$filaments" >"$presets" || fail "cannot build the presets from the Spoolman data"

mkdir -p "$dir"
declare -A written
while IFS= read -r -d '' name && IFS= read -r -d '' text; do
  printf '%s' "$text" >"$dir/$name.ini.new"
  mv "$dir/$name.ini.new" "$dir/$name.ini"
  written["$name.ini"]=1
done <"$presets"

# Presets this script wrote for a filament that is gone from Spoolman.
for file in "$dir"/*.ini; do
  [[ -e $file ]] || continue
  if [[ $(head -n1 "$file") == "$header" && -z ${written["${file##*/}"]:-} ]]; then
    rm "$file"
  fi
done

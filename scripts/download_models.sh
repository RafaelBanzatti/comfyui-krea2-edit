#!/usr/bin/env bash
# Baixa os modelos do Krea 2 para /workspace/models. Arquivos que já existem são pulados.
set -u
M=/workspace/models
mkdir -p $M/{diffusion_models,text_encoders,vae,loras,upscale_models,checkpoints,clip_vision}

dl() {  # dl <url> <pasta> [nome_do_arquivo]
  local url="$1" dir="$2" name="${3:-}"
  [ -z "$name" ] && name="$(basename "${url%%\?*}")"
  if [ -s "$dir/$name" ] && [ ! -f "$dir/$name.aria2" ]; then
    echo "[ok] $name já existe"; return
  fi
  local auth=()
  if [[ "$url" == *huggingface.co* && -n "${HF_TOKEN:-}" ]]; then
    auth=(--header="Authorization: Bearer $HF_TOKEN")
  fi
  echo "[baixando] $name"
  aria2c -x16 -s16 -k1M --continue=true --console-log-level=warn --summary-interval=30 \
         "${auth[@]}" -d "$dir" -o "$name" "$url" \
    && echo "[ok] $name" || echo "[ERRO] falhou: $name"
}

K2=https://huggingface.co/Comfy-Org/Krea-2/resolve/main
EDIT=https://huggingface.co/conradlocke/krea2-identity-edit/resolve/main

# --- Krea 2 Turbo (FP8) + text encoder + VAE ---
dl "$K2/diffusion_models/krea2_turbo_fp8_scaled.safetensors" $M/diffusion_models
dl "$K2/text_encoders/qwen3vl_4b_fp8_scaled.safetensors"     $M/text_encoders
dl "$K2/vae/qwen_image_vae.safetensors"                      $M/vae

# --- LoRA de edição: Identity Edit V2 (uso pessoal/não comercial) ---
dl "$EDIT/krea2_identity_edit_v2.safetensors" $M/loras

# --- Suas LoRAs (repositório público rbanzatti/loras-krea2, sem login) ---
MY=https://huggingface.co/rbanzatti/loras-krea2/resolve/main
dl "$MY/Verite_realism.safetensors"            $M/loras
dl "$MY/disney3d_v1_000002250.safetensors"     $M/loras
dl "$MY/snofs_krea_v1_4.safetensors"            $M/loras
dl "$MY/realism_engine_krea2_v3.1.safetensors"  $M/loras

# --- Opcional: General Edit V2 (DOWNLOAD_GENERAL_EDIT=1) ---
if [ "${DOWNLOAD_GENERAL_EDIT:-0}" = "1" ]; then
  dl "$EDIT/krea2_general_edit_v2.safetensors" $M/loras
fi

# --- LoRAs extras: EXTRA_LORAS="url1 url2 ..." (Hugging Face ou Civitai) ---
# Civitai: o nome real do arquivo vem do servidor; um marcador evita baixar de novo.
mkdir -p $M/loras/.baixados
for u in ${EXTRA_LORAS:-}; do
  if [[ "$u" == *civitai.* ]]; then
    mark="$M/loras/.baixados/$(echo -n "$u" | md5sum | cut -c1-16)"
    [ -f "$mark" ] && { echo "[ok] LoRA Civitai já baixada: $u"; continue; }
    url="$u"
    if [ -n "${CIVITAI_TOKEN:-}" ]; then
      [[ "$url" == *\?* ]] && url="$url&token=$CIVITAI_TOKEN" || url="$url?token=$CIVITAI_TOKEN"
    fi
    echo "[baixando] LoRA Civitai: $u"
    aria2c -x16 -s16 -k1M --console-log-level=warn --content-disposition-default-utf8=true \
           --auto-file-renaming=false --allow-overwrite=true -d $M/loras "$url" \
      && touch "$mark" && echo "[ok] $u" || echo "[ERRO] falhou: $u (a LoRA pode exigir CIVITAI_TOKEN)"
  else
    dl "$u" $M/loras
  fi
done

echo "=== DOWNLOADS FINALIZADOS === (aperte R no ComfyUI para atualizar a lista de modelos)"

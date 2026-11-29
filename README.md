# ComfyUI + Krea 2 (texto → imagem e edição) – Template RunPod

Ao ligar o pod, você já tem:
- ComfyUI (porta **8188**) com o Manager e os nós **comfyui-krea2edit**
- JupyterLab (porta **8888**) pra subir imagens/LoRAs e baixar resultados
- Download automático: **Krea 2 Turbo (FP8)**, text encoder **Qwen3-VL 4B**, **VAE**, LoRA **Identity Edit V2** e suas LoRAs do repositório `rbanzatti/loras-krea2` (**Verite_realism**, **realism_engine**, **snofs** e **disney3d**)
- Pra adicionar mais LoRAs suas: suba no `rbanzatti/loras-krea2` (Hugging Face) e acrescente uma linha `dl "$MY/arquivo.safetensors" $M/loras` no `scripts/download_models.sh`

## Workflows (menu *Workflows* do ComfyUI)
1. **krea2_texto_para_imagem**: prompt + **5 LoRAs** (sua modelo, Verite, realism_engine, snofs, disney3d), todas desativadas/roxas; clique e aperte **Ctrl+B** pra ativar. Padrão: 8 passos, CFG 1, euler_ancestral + bong_tangent (nó RES4LYF), 1024x1536.
2. **krea2_edicao_2_imagens**: **Imagem 1 = referência** (pose, roupa, ângulo, cenário), **Imagem 2 = sua modelo**, com Identity Edit V2. Tem também **5 slots de LoRA** (sua modelo + as 4 do seu Hugging Face), desativados; na edição, use força baixa (0.4-0.6).

Saídas: `/workspace/output/krea2/`

## Passo 1 – Publicar a imagem (igual ao template do Wan)
1. Crie um repositório no GitHub (ex.: `comfyui-krea2-edit`) e suba os arquivos desta pasta.
   ⚠️ O upload pelo navegador pula a pasta `.github`. Crie o arquivo `.github/workflows/docker.yml` na mão (**Add file → Create new file**) e cole o conteúdo.
2. Em *Settings → Secrets and variables → Actions*, crie `DOCKERHUB_USERNAME` e `DOCKERHUB_TOKEN` (pode usar o mesmo token do outro repositório).
3. *Actions → Run workflow*. A imagem sai em `rafaelbanzatti/comfyui-krea2-edit:latest`.

## Passo 2 – Template no RunPod
| Campo | Valor |
|---|---|
| Container Image | `rafaelbanzatti/comfyui-krea2-edit:latest` |
| Container Disk | 30 GB |
| Volume Disk | 50 GB em `/workspace` |
| HTTP Ports | `8188` (ComfyUI), `8888` (Jupyter) |
| TCP Ports | `22` (SSH, opcional) |

**Variáveis de ambiente (opcionais):**
| Variável | Pra quê |
|---|---|
| `JUPYTER_PASSWORD` | Senha do Jupyter (sem ela, o token fica em `/workspace/jupyter_token.txt`) |
| `EXTRA_LORAS` | Links de LoRAs separados por espaço (Hugging Face ou Civitai) |
| `CIVITAI_TOKEN` | Pra baixar LoRAs do Civitai que exigem login |
| `DOWNLOAD_GENERAL_EDIT` | `1` = baixa também a General Edit V2 |
| `COMFY_ARGS` | Já vem com `--enable-cors-header` (corrige o erro 403). Só mexa se souber o que está fazendo |

**GPU:** RTX 4090, 5090, L40S, A6000 ou superior (Krea 2 tem 12B). Imagem com CUDA 12.8, então funciona na série RTX 50.

## Passo 3 – Usar
1. Primeira vez: os modelos (~20 GB) baixam sozinhos. Acompanhe pelo `download.log` no Jupyter; quando aparecer `DOWNLOADS FINALIZADOS`, aperte **R** no ComfyUI.
2. Abra o workflow, suba as imagens, clique em Run.

## Dicas do workflow de edição
- **Ordem fixa:** referência sempre na imagem 1, sua modelo sempre na imagem 2.
- Corte ícones/botões de app das imagens antes de subir.
- Rosto pouco parecido: `ref_boost` 3-4 e/ou `grounding_px` 1024, e ative a LoRA da sua modelo (força 0.6-0.9).
- Imagem duplicada/dividida: baixe `grounding_px` pra 512.
- Gere 3 a 5 e escolha a melhor.

## Licenças
- Krea 2: Krea 2 Community License.
- Identity Edit V2 (conradlocke): **gratuita só para uso pessoal/não comercial**; uso comercial exige licença do autor. Não use para imagens sexuais, difamatórias ou enganosas de pessoas reais sem consentimento.
- Nós comfyui-krea2edit: ver `workflows/LICENSE_comfyui-krea2edit.txt`.

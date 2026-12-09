# llama.cpp_dev

<<<<<<< HEAD
This is a fork of the main [llama.cpp GitHub](https://github.com/ggml-org/llama.cpp) which can be found at https://github.com/ggml-org/llama.cpp.
I have added a few command-line parameters and an example called `data-extraction` (under examples/data-extraction) for the purpose of structuring electronic health record (EHR) note data using LLMs.

This is the code we used for the work in our paper in press (DOI coming soon). For exact reproduction of our prior work ("Large language models for extracting histopathologic diagnoses of colorectal cancer and dysplasia from electronic health records" [PMID: 40973184](https://pubmed.ncbi.nlm.nih.gov/40973184/) [DOI: 10.1136/bmjgast-2025-001896](https://bmjopengastro.bmj.com/content/12/1/e001896)), see the [old repo](https://github.com/bdj34/llama.cpp_data_extraction) at https://github.com/bdj34/llama.cpp_data_extraction. 

Create an issue on this repo or reach out to me at brian.d.johnson97@gmail.com or bdj001@ucsd.edu if you have questions!

To reproduce our implementation and analysis from paper(s), see the directory "reproduce_results". These are broken down further into task-specific directories. The UC-CaRE validation paper (DOI coming soon) is documented under the UC-CaRE sub-directory. There are separate READMEs under each of these directories to make sense of the scripts and what we did. 

**Supported/recommended models and updates:**  
This fork is up to date with the main `llama.cpp` GitHub as of **Nov 11, 2025**. Any models released after that date will likely not work because the main [llama.cpp GitHub](https://github.com/ggml-org/llama.cpp) usually has to make modifications to accomodate new models. I will try to keep this code updated every few months to accomodate newer models and advancements in inference efficiency. Hopefully, this fork can also serve as a guide for people to adapt the main llama.cpp GitHub to suit their needs. If something breaks with updates, I have tagged previous merges (see tags) so that we can go back to older versions of the code if necessary.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

---


## Demo: Air-gapped Server Setup

We focus on compiling this software on a remote server **without internet access**.

**Step 1: Clone, compress, and transfer**
```bash
git clone https://github.com/bdj34/llama.cpp_dev
tar -czvf DESIRED_PATH/llama.cpp_dev.tar.gz -C PATH_USED_FOR_GIT_CLONE/llama.cpp_dev .
```

Transfer `llama.cpp_dev.tar.gz` to the server.  
*(Example: at the VA, I transfer it via MS Teams to my VA computer, then upload it using the VINCI upload tool.)*

**Step 2: Download model and transfer**  

Visit [HuggingFace](https://huggingface.co/briandj97/models_used/tree/main) to download one of the GGUF models used in our work (or use your own).
As in step 1, transfer the gguf file to the remote server.  
*(Example: at the VA, I split the gguf, transfer it via MS Teams to my VA computer, then email VINCI asking them to upload a large file.)*

**Step 3: Unzip and compile**  

Platform dependent: see below.

---

## Unzipping and compiling on Linux

### No GPU
```bash
mkdir llama.cpp_dev
tar -xzvf llama.cpp_dev.tar.gz -C llama.cpp_dev/
cd llama.cpp_dev
cmake -B build --fresh
cmake --build build --config Release
```

### With GPU (CUDA)
```bash
mkdir llama.cpp_dev
tar -xzvf llama.cpp_dev.tar.gz -C llama.cpp_dev/
cd llama.cpp_dev
cmake -B build -DGGML_CUDA=ON --fresh
cmake --build build --config Release
# OR, on older gcc versions which produce error, just build the phenotyping binary
cmake --build build --target llama-data-extraction -j
```

---

## Compiling on Windows

Unzip and expand the .tar.gz (using 7zip), then change directory into the expanded directory.  
Use windows build directions from main llama.cpp repo (https://github.com/ggml-org/llama.cpp/blob/master/docs/build.md).

## Compiling on macOS (Apple Silicon)

*(I have tested this and it should work. Let me know if there are issues.)*
```bash
cd PATH_TO_DIR/llama.cpp_dev
cmake -B build
cmake --build build --config Release
```

## Compiling without cmake (linux and/or mac; deprecated by llama.cpp)
*(I have tested this on older versions, but try to use cmake if possible. If this isn't working, try using older tagged versions of the code.)*
```bash
cd PATH_TO_DIR/llama.cpp_dev
make
```

---

## Example running command (if compiled with cmake)
```bash 
cd ~/llama.cpp_dev
mkdir -p ~/completeness/results

./build/bin/llama-data-extraction \
-m ~/models_gguf/medGemma-27B.gguf \
-sysf ./system_prompts/gemma2/completenessOfResection.txt \
--no-escape --swa-full \
--sequences $(wc -l < ~/completeness/inputs/inputs.txt) \
--parallel 4 --n-predict 30 --batch-size 2048 --n-gpu-layers 0 --ctx-size 16384 \
--temp 0 \
--IDfile ~/completeness/inputs/sid_and_sample.txt \
--grammar-file ./grammars/completenessOfResection.gbnf \
--outDir ~/completeness/results \
--file ~/completeness/inputs/inputs.txt \
--promptFormat gemma2
```

## Example running command (if compiled with make; officially deprecated)  

The only difference is that the path to the binary "data-extraction" changes  

```bash
cd ~/llama.cpp_dev
mkdir -p ~/completeness/results

./llama-data-extraction \
-m ~/models_gguf/medGemma-27B.gguf \
-sysf ./system_prompts/gemma2/completenessOfResection.txt \
--no-escape --swa-full \
--sequences $(wc -l < ~/completeness/inputs/inputs.txt) \
--parallel 4 --n-predict 30 --batch-size 2048 --n-gpu-layers 0 --ctx-size 16384 \
--temp 0 \
--IDfile ~/completeness/inputs/sid_and_sample.txt \
--grammar-file ./grammars/completenessOfResection.gbnf \
--outDir ~/completeness/results \
--file ~/completeness/inputs/inputs.txt \
--promptFormat gemma2
```

## Parameter Descriptions

| Parameter | Description |
|----------|-------------|
| `-m <path>` | Path to the GGUF model file to use for inference. |
| `--sequences <int>` | Total number of input sequences (e.g., pathology reports) to process. |
| `--parallel <int>` | Number of prompts to process in parallel. |
| `--n-predict <int>` | Maximum number of tokens to generate for each prompt. Anything above 1 should be sufficient for a "yes"/"no" |
| `--batch-size <int>` | Token batch size for inference. I recommend setting to 2048 because I sometimes observed errors for other values. |
| `--n-gpu-layers <int>` | Number of model layers to offload to the GPU. Set to 99 for all if your entire model+context fits on your GPU. Set to 0 for CPU only inference. If you have a small GPU and want to do partial offloading, you can set this accordingly (see main [llama.cpp GitHub](https://github.com/ggml-org/llama.cpp) for more info). |
| `--ctx-size <int>` | Context size in tokens. Must be less than or equal to the model’s maximum context length multiplied by value given for `--parallel`. Also, must be low enough so that the model+context fits within your GPU VRAM (or CPU+GPU RAM if doing partial offloading or CPU RAM if only using CPU). |
| `--temp <float>` | Temperature for sampling; 0 means deterministic output. We always used 0. |
| `--sysf <path>` | Path to system prompt file. This must be a .txt file. Examples we used are found in `system_prompts` directory. |
| `--IDFile <path>` | Path to txt file containing identifiers for each input (one line per identifier). This can be patient IDs, note IDs, or any other ID that is useful. Identifier will be saved with LLM answer as tab separated txt file. |
| `--grammar-file <path>` | Path to the GBNF grammar file used to constrain output format. |
| `--outDir <path>` | Directory where output files will be saved. |
| `--file <path>` | Path to the input file containing text to process. Each input should be on a new line, with new lines within each input escaped "\n" -> "\\\n". The current logic converts the "\\\n" to "\n" before inference. |
| `--promptFormat <name>` | Prompt formatting to match with formatting model was trained on (Options: `gemma2`, `llama3`, `mistral` or `phi3`). |
| `--no-escape` | Whether to process escape sequences. Must be included or the inputs will not be processed correctly. 
| `--swa-full` | SWA = Sliding window attention. This may not be necessary but I've had errors when leaving it out that resolve when including it. See [main repo](https://github.com/ggml-org/llama.cpp) for details. 




# To stay up-to-date with the GGML public repo:
## Merge from ggerganov/ repo
git checkout master

git pull ggml master --no-rebase

# Manually resolve merges (or do in Merge editor in VS code), then do:
git add .
git commit

=======
![llama.cpp](https://raw.githubusercontent.com/ggml-org/llama-brand/refs/heads/master/logo/svg/cover/llama-cpp/cover-llama-cpp-dark.svg)

<div align="center">

<b>LLM inference in C/C++</b>

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Release](https://img.shields.io/github/v/release/ggml-org/llama.cpp?color=brightgreen)](https://github.com/ggml-org/llama.cpp/releases?q=tag:v1)
[![Nightly](https://img.shields.io/github/v/release/ggml-org/llama.cpp?label=nightly&filter=b*&color=orange)](https://github.com/ggml-org/llama.cpp/releases?q=b)
[![Server](https://img.shields.io/github/actions/workflow/status/ggml-org/llama.cpp/server.yml?label=Server)](https://github.com/ggml-org/llama.cpp/actions/workflows/server.yml)
[![Docker](https://img.shields.io/github/actions/workflow/status/ggml-org/llama.cpp/docker.yml?label=Docker)](https://github.com/ggml-org/llama.cpp/actions/workflows/docker.yml)
[![Winget](https://img.shields.io/github/actions/workflow/status/ggml-org/llama.cpp/winget.yml?label=Winget)](https://github.com/ggml-org/llama.cpp/actions/workflows/winget.yml)

[v1.0.0](https://huggingface.co/blog/ggml-org/llama-cpp-v1) / [ggml](https://github.com/ggml-org/ggml) / [ops](https://github.com/ggml-org/llama.cpp/blob/master/docs/ops.md) / [maintainer PRs](https://github.com/ggml-org/llama.cpp/pulls?q=is%3Apr%20is%3Aopen%20draft%3AFalse%20(author%3Asanmai%20OR%20author%3Argerganov%20OR%20author%3AKitaitiMakoto%20OR%20author%3Adanbev%20OR%20author%3Aaldehir%20OR%20author%3Amax-krasnyansky%20OR%20author%3ACISC%20OR%20author%3Aggerganov%20OR%20author%3Aam17an%20OR%20author%3Ajhen0409%20OR%20author%3Abartowski1182%20OR%20author%3Anikwen%20OR%20author%3Ahipudding%20OR%20author%3Aravi9%20OR%20author%3AServeurpersoCom%20OR%20author%3Athelittlefireman%20OR%20author%3Apwilkin%20OR%20author%3Areeselevine%20OR%20author%3Angxson%20OR%20author%3Ajeffbolznv%20OR%20author%3Amarty1885%20OR%20author%3A0cc4m%20OR%20author%3ATitaniumtown%20OR%20author%3Aangt%20OR%20author%3AIMbackK%20OR%20author%3Aarthw%20OR%20author%3AJohannesGaessler%20OR%20author%3AORippler%20OR%20author%3Aruixiang63%20OR%20author%3Axctan%20OR%20author%3AmasterFoad%20OR%20author%3Aallozaur%20OR%20author%3AAndreas-Krebbel%20OR%20author%3Ayomaytk%20OR%20author%3Aaendk%20OR%20author%3Awine99%20OR%20author%3Agaugarg-nv%20OR%20author%3Ataronaeo%20OR%20author%3Aforforever73%20OR%20author%3Achaxu01%20OR%20author%3Alhez%20OR%20author%3AAlekseiNikiforovIBM%20OR%20author%3Anetrunnereve%20OR%20author%3Afairydreaming%20OR%20author%3Aynankani%20OR%20author%3Aanujj)%20sort%3Aupdated-desc) / [dev stats](https://github.com/ggml-org/llama.cpp-dev) / [lib llama API](https://github.com/ggml-org/llama.cpp/issues/9289) / [llama-server REST API](https://github.com/ggml-org/llama.cpp/issues/9291)

</div>

## Description

The main goal of `llama.cpp` is to enable LLM (and MLLM) inference with minimal setup and state-of-the-art performance on a wide range of hardware - locally and in the cloud.

The `llama.cpp` project is built on top of the [ggml](https://github.com/ggml-org/ggml) library.

## Quick start

A few options to get `llama.cpp` installed on your machine:

```bash
# curl
curl -LsSf https://llama.app/install.sh | sh

# powershell
irm https://llama.app/install.ps1 | iex
```

- Visit https://llama.app and follow the instructions
- Run with Docker - see our [Docker documentation](docs/docker.md)
- Download pre-built binaries from the [releases page](https://github.com/ggml-org/llama.cpp/releases)
- Build from source by cloning this repository - check out [our build guide](docs/build.md)

Once installed:

```sh
# Download and run a model directly from Hugging Face
llama cli -hf ggml-org/Qwen3.5-0.8B-GGUF

# Launch OpenAI-compatible API server
llama serve -hf ggml-org/Qwen3.5-0.8B-GGUF
```

<table align="center">
    <tr>
        <td align="center" width=50%>
            <img width="1310" height="888" alt="VLM session with `llama cli`" src="https://github.com/user-attachments/assets/88726b48-1713-48aa-a525-95a02e78afc4" />
            <i>VLM session with <b>llama cli</b></i>
        </td>
        <td align="center">
            <img width="1392" height="958" alt="Llama Chat, the built-in chat app, against `llama serve` running Qwen 3.6" src="https://github.com/user-attachments/assets/b402f972-2e32-4def-8771-8d849f08cf2e" />
            <i>Llama Chat, the built-in chat app, against <b>llama serve</b></i>
        </td>
    </tr>
<table>

## Documentation

#### Tools

- [cli](tools/cli/README.md)
- [completion](tools/completion/README.md)
- [server](tools/server/README.md)
- [Text-to-speech (TTS) models](docs/multimodal/tts.md)
- [GBNF grammars](grammars/README.md)

#### Development

- [How to build](docs/build.md)
- [Running on Docker](docs/docker.md)
- [Build on Android](docs/android.md)
- [Multi-GPU usage](docs/multi-gpu.md)
- [Performance troubleshooting](docs/development/token_generation_performance_tips.md)
- [GGML tips & tricks](https://github.com/ggml-org/llama.cpp/wiki/GGML-Tips-&-Tricks)
- [XCFramework](docs/xcframework.md)
- [Completions](docs/completions.md)
- [Models](docs/models.md)
- [Release process](docs/release.md)

## Contributing

- Contributors can open PRs
- Collaborators will be invited based on contributions
- Maintainers can push to branches in the `llama.cpp` repo and merge PRs into the `master` branch
- Any help with managing issues, PRs and projects is very appreciated!
- Read the [CONTRIBUTING.md](CONTRIBUTING.md) for more information

## Acknowledgements

- [yhirose/cpp-httplib](https://github.com/yhirose/cpp-httplib) - Single-header HTTP server, used by `llama-server` - MIT license
- [nothings/stb](https://github.com/nothings/stb) - Single-header image format decoder, used by multimodal subsystem - Public domain
- [nlohmann/json](https://github.com/nlohmann/json) - Single-header JSON library, used by various tools/examples - MIT License
- [mackron/miniaudio](https://github.com/mackron/miniaudio) - Single-header audio format decoder, used by multimodal subsystem - Public domain
- [sheredom/subprocess.h](https://github.com/sheredom/subprocess.h) - Single-header process launching solution for C and C++ - Public domain
>>>>>>> 279ba5e94eafd82b0ef120dcfae8ba09af4ddc12

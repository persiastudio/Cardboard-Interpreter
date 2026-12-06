Cb - Cardboard Language



[Sinais]

{ }: São os parênteses do Cb. Delimitam a lista de argumentos de um comando e as invocações aninhadas. Ex: set sprite {global get {dummbert\_sprite}}

| \: São as chaves do Cb. Delimitam blocos de statements (if, else, for, while), no estilo Allman. Ex:

```
if global chk {"test"}
|
    dummy destroy 11
\
```

( ): Delimita um struct. Ex: (name: "dummbert", hp: 10)

\[ \]: Delimita um array. Ex: \[1, 2, 3\]



[System]

krnl upload {type, name}: Permite ao usuário adicionar um recurso e nomeá-lo. Ao enviar o comando, uma caixa se abrirá buscando pelo recurso.

krnl set var {value}: Modifica uma variável do sistema



[Command line]

assume (comando):

Ao invés de digitar por ex. "dummy" o tempo todo, faz o SO assumir que se trata desse comando,

permitindo ao usuário omitir um comando usado o tempo todo.

Essa função permite o uso espaçado (sem { }), pois é um comando à um comando.


assume end: 

Encerra a assunção ativa.


echo {text}: Faz a CLI retornar o texto que você digitar

debug:

Função de debugging, retorna constantemente valores definidos ao debugger.

* set {id, command, value}: Permite definir e alterar os valores mostrados. Comandos:

  * name: nomeia o valor do debug
  * value: atribui o resultado à um valor ou uma variável
  * color: atribui uma cor ao texto daquele ID no debugger
* clear {id}: Restaura a entrada selecionada aos valores padrão


dummy: 

Essa função complexa permite manipular objetos. Argumentos:

* spawn {id, type, x, y, layer, (variáveis)}: Cria um objeto com ID buscável. Type = object ou widget. Os campos do struct viram variáveis locais do dummy.
* lvar {id, type, value}: Cria ou edita uma variável local dentro do dummy. Tipo normal, real, string, array, struct...
* set {id, cmd}: Função que permite alterar o sprite do dummy. Comandos:

  * sprite: o sprite do dummy
  * frame: o image\_index do sprite
  * alpha: a transparência do sprite do dummy
  * scale-x: o scaling horizontal do sprite do dummy
  * scale-y: o scaling vertical do sprite do dummy
  * focus-x: a origem horizontal do sprite do dummy
  * focus-y: a origem vertical do sprite do dummy
* destroy id: Destrói um dummy
* move {id, x, y}: manipula o posicionamento de um dummy
* assume-id id: Faz um ID de dummy ser sempre assumido, permitindo omitir o ID. Funciona apenas com o comando "assume dummy" ativado.
* unassume-id: encerra a assumpção de ID do dummy.

Exemplo: 

assume dummy

assume-id 14

spawn {object, 234, 101, 0, (name: "dummbert")}

set sprite {global get {dummbert\_sprite}}

unassume-id

destroy 11

assume end



[Control flow]

if, else e else if (encadeado). O bloco vem depois da condição, no estilo Allman:

```
if global chk {"test"}
|
    dummy destroy 11
\
else
|
    echo {"nada"}
\
```

Comparações para condições: eq, ne, lt, le, gt, ge {a, b} — igual, diferente, menor, menor ou igual, maior, maior ou igual. Também existem true e false (sem argumentos).

while condição: repete o bloco enquanto a condição for verdadeira.

```
set {count, 0}

while lt {get {count}, 3}
|
    echo {get {count}}
    set {count, add {get {count}, 1}}
\
```

for variável {início, fim, passo}: conta a variável de início até fim (fim exclusivo), de passo em passo. Passo padrão 1; negativo conta para trás. A variável é acessível com get dentro do bloco.

```
for i {0, 3}
|
    echo {get {i}}
\
```

break: sai do loop mais interno.

continue: pula para a próxima iteração do loop.

```
for i {0, 10, 1}
|
    if gt {get {i}, 7}
    |
        break
    \
    if eq {get {i}, 3}
    |
        continue
    \
    echo {get {i}}
\
```



[Global]

global cmd {name, value}:

Permite a manipulação de globais. 

* cmd: Define o comando executado

  * set: Define ou edita uma variável global, acessível entre todos os apps e objetos
  * get: Getta o valor de uma global
  * chk: Verifica a existência dessa global
* name: nome da Global à checar ou criar
* value: Variável que permite definir o valor ao criar ou editar uma global. Deve ser omitido caso comandos get/chk, sem vírgula. (global get {name})

Exemplo: global set {"general\_task", 0}



[DLL Handling]

dll-def {name, calltype, restype, argnumb, argtype\[0], argtype\[1], ...argtype\[10]}:

Essa função permite definir DLLs externas, mas funciona apenas com manifests.

* name: nome da função
* calltype: cdecl ou stdcall
* restype: Tipo de resultado esperado (real ou string)
* argnumb: Número de argumentos da função (até 10)
* argtype: Tipo de cada argumento (real ou string)


dll-xdef {dll, name, calltype, restype, argnumb, argtype\[0], argtype\[1], ...argtype\[10]}:

É a mesma coisa de dll-def, mas permite funcionar fora de manifests. Exige nome da DLL. 

Precisa estar na pasta Extensions.


dll-call {id, args\[0-10]}:

Essa função permite ao usuário se comunicar com uma DLL já definida.

* id: nome da DLL
* args: o argumento a ser passado à função.


dll-free id:

Função que permite encerrar DLLs e limpar a memória com segurança.

* id: nome da DLL.


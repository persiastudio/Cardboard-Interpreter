/// ============================================================
/// Cb - Cardboard Language - Interpretador v4
/// Gramática: { } = parênteses (argumentos / invocações aninhadas)
///            | \ = chaves (blocos de statements: if / else / while / for)
///            ( ) = struct      [ ] = array
/// Novidades v4: while, for, break, continue,
///               comparações (eq ne lt le gt ge), struct ( ), array [ ]
/// Estilo: Allman em TODO o código. Sem prefixo underline em variáveis.
/// ============================================================

/// Proteção contra loop infinito: máximo de iterações por loop
#macro CB_LOOP_LIMIT 1000000

/// Inicializa o runtime da Cb para o app atual
function cb_init(app_name)
{
    global.cb_runtime =
    {
        app_name: app_name,
        dll_path: "",
        section: "",
        in_cleanup: false,
        cleanup_queue: [],
        vars: {},
        step_divide: 1,
        functions: {},
        assume_cmd: "",
        assume_id: -1,
        break_flag: false,
        continue_flag: false,
        had_error: false
    };
}

/// Reporta erro com linha; marca o runtime para parar
function cb_error(msg, line)
{
    var rt = global.cb_runtime;
    rt.had_error = true;
    var text = "[Cb][" + rt.app_name + "]";
    if (line > 0)
    {
        text += "[linha " + string(line) + "]";
    }
    text += " " + msg;
    show_debug_message(text);
}

/// Lê um arquivo .cb inteiro para string
function cb_read_text(path)
{
    var file = file_text_open_read(path);
    if (file == -1)
    {
        cb_error("arquivo não encontrado: " + path, 0);
        return "";
    }
    var src = "";
    while (!file_text_eof(file))
    {
        src += file_text_readln(file) + "\n";
    }
    file_text_close(file);
    return src;
}

/// "apps/tinycef.cb" -> "tinycef.dll" (manifesto que sabe o próprio nome)
function cb_base_name(path)
{
    var base = path;
    var i = string_length(base);
    while (i >= 1)
    {
        var ch = string_char_at(base, i);
        if (ch == "/" || ch == "\\")
        {
            base = string_copy(base, i + 1, string_length(base) - i);
            break;
        }
        i--;
    }
    i = string_length(base);
    while (i >= 1)
    {
        if (string_char_at(base, i) == ".")
        {
            base = string_copy(base, 1, i - 1);
            break;
        }
        i--;
    }
    return base + ".dll";
}

/// Carrega, tokeniza, parseia e executa um script Cb
function cb_run(path)
{
    var rt = global.cb_runtime;
    if (rt.dll_path == "")
    {
        rt.dll_path = cb_base_name(path);
    }
    var src = cb_read_text(path);
    if (rt.had_error)
    {
        return;
    }
    var tokens = cb_tokenize(src);
    var statements = cb_parse(tokens);
    var i = 0;
    while (i < array_length(statements) && !rt.had_error)
    {
        if (rt.section == "cleanup" && !rt.in_cleanup)
        {
            array_push(rt.cleanup_queue, statements[i]);
        }
        else
        {
            cb_exec_statement(statements[i]);
        }
        i++;
    }
}

/// Esvazia a fila de statements da seção dll-cleanup
function cb_run_cleanup()
{
    var rt = global.cb_runtime;
    rt.in_cleanup = true;
    while (array_length(rt.cleanup_queue) > 0 && !rt.had_error)
    {
        var node = array_shift(rt.cleanup_queue);
        cb_exec_statement(node);
    }
    rt.in_cleanup = false;
}

/// ============================================================
/// Tokenizer
/// ============================================================

/// Caracteres que quebram uma palavra
function cb_is_break(ch)
{
    return ch == "\n" || ch == " " || ch == "\t" || ch == "\r" || ch == "|" || ch == "\\" || ch == "{" || ch == "}" || ch == "," || ch == "\"" || ch == "(" || ch == ")" || ch == "[" || ch == "]" || ch == ":";
}

/// Transforma o source em tokens: word, str, lbrack, rbrack, lparen, rparen, lsquare, rsquare, colon, pipe, endpipe, comma, nl
function cb_tokenize(src)
{
    var tokens = [];
    var len = string_length(src);
    var i = 1;
    var line = 1;
    var word = "";
    while (i <= len)
    {
        var ch = string_char_at(src, i);
        if (cb_is_break(ch))
        {
            if (word != "")
            {
                array_push(tokens, { type: "word", text: word, line: line });
                word = "";
            }
            if (ch == "\n")
            {
                array_push(tokens, { type: "nl", text: "\n", line: line });
                line++;
                i++;
            }
            else if (ch == "|")
            {
                array_push(tokens, { type: "pipe", text: "|", line: line });
                i++;
            }
            else if (ch == "\\")
            {
                array_push(tokens, { type: "endpipe", text: "\\", line: line });
                i++;
            }
            else if (ch == "{")
            {
                array_push(tokens, { type: "lbrack", text: "{", line: line });
                i++;
            }
            else if (ch == "}")
            {
                array_push(tokens, { type: "rbrack", text: "}", line: line });
                i++;
            }
            else if (ch == "(")
            {
                array_push(tokens, { type: "lparen", text: "(", line: line });
                i++;
            }
            else if (ch == ")")
            {
                array_push(tokens, { type: "rparen", text: ")", line: line });
                i++;
            }
            else if (ch == "[")
            {
                array_push(tokens, { type: "lsquare", text: "[", line: line });
                i++;
            }
            else if (ch == "]")
            {
                array_push(tokens, { type: "rsquare", text: "]", line: line });
                i++;
            }
            else if (ch == ":")
            {
                array_push(tokens, { type: "colon", text: ":", line: line });
                i++;
            }
            else if (ch == ",")
            {
                array_push(tokens, { type: "comma", text: ",", line: line });
                i++;
            }
            else if (ch == "\"")
            {
                // string com escape \"
                i++;
                var text = "";
                var closed = false;
                while (i <= len)
                {
                    var c2 = string_char_at(src, i);
                    if (c2 == "\\" && i < len && string_char_at(src, i + 1) == "\"")
                    {
                        text += "\"";
                        i += 2;
                        continue;
                    }
                    if (c2 == "\"")
                    {
                        closed = true;
                        i++;
                        break;
                    }
                    if (c2 == "\n")
                    {
                        break;
                    }
                    text += c2;
                    i++;
                }
                if (!closed)
                {
                    cb_error("string sem fechamento", line);
                }
                array_push(tokens, { type: "str", text: text, line: line });
            }
            else
            {
                // espaço, tab ou CR: só separa
                i++;
            }
            continue;
        }
        // comentario //
        if (ch == "/" && i < len && string_char_at(src, i + 1) == "/")
        {
            while (i <= len && string_char_at(src, i) != "\n")
            {
                i++;
            }
            continue;
        }
        word += ch;
        i++;
    }
    if (word != "")
    {
        array_push(tokens, { type: "word", text: word, line: line });
    }
    return tokens;
}

/// ============================================================
/// Literais
/// ============================================================

/// "14", "-3.5" -> true
function cb_is_number(text)
{
    if (text == "")
    {
        return false;
    }
    var len = string_length(text);
    var pos = 1;
    if (string_char_at(text, 1) == "-")
    {
        pos = 2;
    }
    if (pos > len)
    {
        return false;
    }
    var saw_digit = false;
    var saw_dot = false;
    while (pos <= len)
    {
        var ch = string_char_at(text, pos);
        if (ch == ".")
        {
            if (saw_dot)
            {
                return false;
            }
            saw_dot = true;
        }
        else
        {
            if (string_pos(ch, "0123456789") == 0)
            {
                return false;
            }
            saw_digit = true;
        }
        pos++;
    }
    return saw_digit;
}

/// Palavra solta vira número se parsear como número
function cb_lit_value(text)
{
    if (cb_is_number(text))
    {
        return real(text);
    }
    return text;
}

/// ============================================================
/// Parser
/// Cursor global: global.cb_parse_pos
/// Node cmd:     { type: "cmd", path: [], args: [], line, block: [], elseblock: [], assume_ok }
/// Node if:      { type: "if", condition: nodeCmd, block: [], elseblock: [], line }
/// Node while:   { type: "while", condition: nodeCmd, block: [], line }
/// Node for:     { type: "for", varname, args: [início, fim, passo], block: [], line }
/// Arg literal:  { kind: "lit", value, line }
/// Arg comando:  { kind: "cmd", node: nodeCmd, line }
/// Arg struct:   { kind: "struct", fields: [{name, value}], line }
/// Arg array:    { kind: "array", items: [], line }
/// Profundidade de loop (valida break/continue): global.cb_loop_depth
/// ============================================================

function cb_skip_nl(tokens)
{
    while (global.cb_parse_pos < array_length(tokens) && tokens[global.cb_parse_pos].type == "nl")
    {
        global.cb_parse_pos++;
    }
}

/// Pula tokens até a próxima quebra de linha (recuperação de erro)
function cb_skip_line(tokens)
{
    while (global.cb_parse_pos < array_length(tokens) && tokens[global.cb_parse_pos].type != "nl")
    {
        global.cb_parse_pos++;
    }
}

/// Olha a frente (sem consumir): existe um | abrindo bloco?
function cb_peek_is_pipe(tokens)
{
    var i = global.cb_parse_pos;
    while (i < array_length(tokens) && tokens[i].type == "nl")
    {
        i++;
    }
    return i < array_length(tokens) && tokens[i].type == "pipe";
}

/// Olha a frente (sem consumir): existe essa palavra?
function cb_peek_is_word(tokens, word)
{
    var i = global.cb_parse_pos;
    while (i < array_length(tokens) && tokens[i].type == "nl")
    {
        i++;
    }
    return i < array_length(tokens) && tokens[i].type == "word" && tokens[i].text == word;
}

/// Parseia todos os statements do arquivo
function cb_parse(tokens)
{
    var rt = global.cb_runtime;
    var statements = [];
    global.cb_parse_pos = 0;
    global.cb_loop_depth = 0;
    while (global.cb_parse_pos < array_length(tokens) && !rt.had_error)
    {
        var node = cb_parse_statement(tokens);
        if (node != undefined)
        {
            array_push(statements, node);
        }
    }
    return statements;
}

/// Parseia uma statement
/// Caminho = palavras até o primeiro número/string
/// Depois: {lista de argumentos} OU argumentos soltos até o fim da linha
function cb_parse_statement(tokens)
{
    var count = array_length(tokens);
    cb_skip_nl(tokens);
    if (global.cb_parse_pos >= count)
    {
        return undefined;
    }
    var tok = tokens[global.cb_parse_pos];
    if (tok.type == "pipe" || tok.type == "endpipe" || tok.type == "rbrack" || tok.type == "comma" || tok.type == "lbrack" || tok.type == "str" || tok.type == "lparen" || tok.type == "rparen" || tok.type == "lsquare" || tok.type == "rsquare" || tok.type == "colon")
    {
        cb_error("token inesperado '" + tok.text + "'", tok.line);
        cb_skip_line(tokens);
        return undefined;
    }
    var path = [];
    var line = tok.line;
    while (global.cb_parse_pos < count)
    {
        var t = tokens[global.cb_parse_pos];
        if (t.type != "word" || cb_is_number(t.text))
        {
            break;
        }
        array_push(path, t.text);
        global.cb_parse_pos++;
    }
    if (array_length(path) == 0)
    {
        cb_error("comando esperado", line);
        cb_skip_line(tokens);
        return undefined;
    }
    if (path[0] == "if")
    {
        return cb_parse_if(tokens, path, line);
    }
    if (path[0] == "while")
    {
        return cb_parse_while(tokens, path, line);
    }
    if (path[0] == "for")
    {
        return cb_parse_for(tokens, path, line);
    }
    if (path[0] == "else")
    {
        cb_error("else sem if", line);
        cb_skip_line(tokens);
        return undefined;
    }
    if (path[0] == "break" || path[0] == "continue")
    {
        if (array_length(path) > 1)
        {
            cb_error(path[0] + " não leva argumentos", line);
            cb_skip_line(tokens);
            return undefined;
        }
        if (global.cb_loop_depth <= 0)
        {
            cb_error(path[0] + " fora de loop", line);
            cb_skip_line(tokens);
            return undefined;
        }
        return { type: "cmd", path: path, args: [], line: line, block: [], elseblock: [], assume_ok: false };
    }
    var args = [];
    // Allman: a lista de argumentos pode vir na linha seguinte
    var save = global.cb_parse_pos;
    cb_skip_nl(tokens);
    if (global.cb_parse_pos < count && tokens[global.cb_parse_pos].type == "lbrack")
    {
        args = cb_parse_arglist(tokens);
    }
    else
    {
        global.cb_parse_pos = save;
        // argumentos soltos: números, strings e palavras até o fim da linha
        while (global.cb_parse_pos < count)
        {
            var t2 = tokens[global.cb_parse_pos];
            if (t2.type == "nl" || t2.type == "pipe")
            {
                break;
            }
            if (t2.type == "endpipe" || t2.type == "rbrack" || t2.type == "lbrack" || t2.type == "lparen" || t2.type == "rparen" || t2.type == "lsquare" || t2.type == "rsquare" || t2.type == "colon")
            {
                cb_error("token inesperado '" + t2.text + "'", t2.line);
                global.cb_parse_pos++;
                break;
            }
            if (t2.type == "word" || t2.type == "str")
            {
                array_push(args, { kind: "lit", value: cb_lit_value(t2.text), line: t2.line });
            }
            global.cb_parse_pos++;
        }
    }
    var node = { type: "cmd", path: path, args: args, line: line, block: [], elseblock: [], assume_ok: true };
    if (cb_peek_is_pipe(tokens))
    {
        node.block = cb_parse_block(tokens);
        cb_error("bloco | \\ só faz sentido após um if / while / for", node.line);
    }
    return node;
}

/// Parseia: if <invocação> | bloco \ [else | bloco \]
/// A condição é uma invocação completa (caminho + {argumentos})
function cb_parse_if(tokens, path, line)
{
    var count = array_length(tokens);
    var condPath = [];
    var i = 1;
    while (i < array_length(path))
    {
        array_push(condPath, path[i]);
        i++;
    }
    var condArgs = [];
    var save = global.cb_parse_pos;
    cb_skip_nl(tokens);
    if (global.cb_parse_pos < count && tokens[global.cb_parse_pos].type == "lbrack")
    {
        condArgs = cb_parse_arglist(tokens);
    }
    else
    {
        global.cb_parse_pos = save;
        // condição solta na linha: literais
        while (global.cb_parse_pos < count && tokens[global.cb_parse_pos].type != "nl" && tokens[global.cb_parse_pos].type != "pipe")
        {
            var t = tokens[global.cb_parse_pos];
            if (t.type == "word" || t.type == "str")
            {
                array_push(condArgs, { kind: "lit", value: cb_lit_value(t.text), line: t.line });
            }
            global.cb_parse_pos++;
        }
    }
    var condition = { type: "cmd", path: condPath, args: condArgs, line: line, block: [], elseblock: [], assume_ok: false };
    if (array_length(condPath) == 0 && array_length(condArgs) == 0)
    {
        cb_error("if sem condição", line);
    }
    var thenBlock = [];
    if (cb_peek_is_pipe(tokens))
    {
        thenBlock = cb_parse_block(tokens);
    }
    var elseBlock = [];
    if (cb_peek_is_word(tokens, "else"))
    {
        cb_skip_nl(tokens);
        global.cb_parse_pos++;
        if (cb_peek_is_pipe(tokens))
        {
            elseBlock = cb_parse_block(tokens);
        }
        else
        {
            if (cb_peek_is_word(tokens, "if"))
            {
                // else if encadeado
                var chain = cb_parse_statement(tokens);
                if (chain != undefined)
                {
                    array_push(elseBlock, chain);
                }
            }
            else
            {
                cb_error("else sem bloco | \\ ou if", line);
            }
        }
    }
    return { type: "if", condition: condition, block: thenBlock, elseblock: elseBlock, line: line };
}

/// Parseia: while <invocação> | bloco \
/// A condição é uma invocação completa (caminho + {argumentos}), igual ao if
function cb_parse_while(tokens, path, line)
{
    var count = array_length(tokens);
    var condPath = [];
    var i = 1;
    while (i < array_length(path))
    {
        array_push(condPath, path[i]);
        i++;
    }
    var condArgs = [];
    var save = global.cb_parse_pos;
    cb_skip_nl(tokens);
    if (global.cb_parse_pos < count && tokens[global.cb_parse_pos].type == "lbrack")
    {
        condArgs = cb_parse_arglist(tokens);
    }
    else
    {
        global.cb_parse_pos = save;
        // condição solta na linha: literais
        while (global.cb_parse_pos < count && tokens[global.cb_parse_pos].type != "nl" && tokens[global.cb_parse_pos].type != "pipe")
        {
            var t = tokens[global.cb_parse_pos];
            if (t.type == "word" || t.type == "str")
            {
                array_push(condArgs, { kind: "lit", value: cb_lit_value(t.text), line: t.line });
            }
            global.cb_parse_pos++;
        }
    }
    var condition = { type: "cmd", path: condPath, args: condArgs, line: line, block: [], elseblock: [], assume_ok: false };
    if (array_length(condPath) == 0 && array_length(condArgs) == 0)
    {
        cb_error("while sem condição", line);
    }
    var body = [];
    if (cb_peek_is_pipe(tokens))
    {
        global.cb_loop_depth++;
        body = cb_parse_block(tokens);
        global.cb_loop_depth--;
    }
    else
    {
        cb_error("while sem bloco | \\ (estilo Allman: | na linha seguinte)", line);
    }
    return { type: "while", condition: condition, block: body, line: line };
}

/// Parseia: for variável {início, fim, [passo]} | bloco \
/// Também aceita a variável dentro da lista: for {variável, início, fim, [passo]}
function cb_parse_for(tokens, path, line)
{
    var count = array_length(tokens);
    var varName = "";
    if (array_length(path) >= 2)
    {
        varName = path[1];
    }
    var range = [];
    var save = global.cb_parse_pos;
    cb_skip_nl(tokens);
    if (global.cb_parse_pos < count && tokens[global.cb_parse_pos].type == "lbrack")
    {
        range = cb_parse_arglist(tokens);
    }
    else
    {
        global.cb_parse_pos = save;
        cb_error("for espera {início, fim, [passo]} (ex: for i {0, 10, 1})", line);
    }
    if (varName == "")
    {
        if (array_length(range) > 0 && range[0].kind == "lit" && is_string(range[0].value))
        {
            varName = string(range[0].value);
            array_delete(range, 0);
        }
        else
        {
            cb_error("for sem variável (use: for i {início, fim, [passo]})", line);
        }
    }
    if (array_length(range) < 2)
    {
        cb_error("for espera {início, fim, [passo]}", line);
    }
    var body = [];
    if (cb_peek_is_pipe(tokens))
    {
        global.cb_loop_depth++;
        body = cb_parse_block(tokens);
        global.cb_loop_depth--;
    }
    else
    {
        cb_error("for sem bloco | \\ (estilo Allman: | na linha seguinte)", line);
    }
    return { type: "for", varname: varName, args: range, block: body, line: line };
}

/// Parseia um bloco | statements \
function cb_parse_block(tokens)
{
    var rt = global.cb_runtime;
    var count = array_length(tokens);
    cb_skip_nl(tokens);
    if (global.cb_parse_pos >= count || tokens[global.cb_parse_pos].type != "pipe")
    {
        cb_error("bloco | esperado", 0);
        return [];
    }
    global.cb_parse_pos++;
    var statements = [];
    while (true)
    {
        cb_skip_nl(tokens);
        if (global.cb_parse_pos >= count)
        {
            cb_error("bloco sem fechamento \\", 0);
            break;
        }
        if (tokens[global.cb_parse_pos].type == "endpipe")
        {
            global.cb_parse_pos++;
            break;
        }
        var node = cb_parse_statement(tokens);
        if (node != undefined)
        {
            array_push(statements, node);
        }
        if (rt.had_error)
        {
            break;
        }
    }
    return statements;
}

/// Parseia {item, item, ...}
/// Item: literal, struct (...), array [...] OU invocação aninhada (palavra... {argumentos})
function cb_parse_arglist(tokens)
{
    var count = array_length(tokens);
    global.cb_parse_pos++;
    var items = [];
    while (true)
    {
        cb_skip_nl(tokens);
        if (global.cb_parse_pos >= count)
        {
            cb_error("argumentos sem fechamento }", 0);
            break;
        }
        var tok = tokens[global.cb_parse_pos];
        if (tok.type == "rbrack")
        {
            global.cb_parse_pos++;
            break;
        }
        if (tok.type == "comma")
        {
            // tolera vírgula sobrando
            global.cb_parse_pos++;
            continue;
        }
        var item = cb_parse_value(tokens);
        if (item != undefined)
        {
            array_push(items, item);
        }
        if (global.cb_runtime.had_error)
        {
            break;
        }
        // separador ou fechamento
        cb_skip_nl(tokens);
        if (global.cb_parse_pos >= count)
        {
            cb_error("argumentos sem fechamento }", 0);
            break;
        }
        var after = tokens[global.cb_parse_pos];
        if (after.type == "comma")
        {
            global.cb_parse_pos++;
        }
        else
        {
            if (after.type != "rbrack")
            {
                cb_error("esperado , ou }", after.line);
                global.cb_parse_pos++;
            }
        }
    }
    return items;
}

/// Parseia um valor: literal, struct (...), array [...] ou invocação aninhada
function cb_parse_value(tokens)
{
    var count = array_length(tokens);
    cb_skip_nl(tokens);
    if (global.cb_parse_pos >= count)
    {
        cb_error("valor esperado", 0);
        return undefined;
    }
    var tok = tokens[global.cb_parse_pos];
    if (tok.type == "str")
    {
        global.cb_parse_pos++;
        return { kind: "lit", value: tok.text, line: tok.line };
    }
    if (tok.type == "lparen")
    {
        return cb_parse_struct(tokens);
    }
    if (tok.type == "lsquare")
    {
        return cb_parse_array(tokens);
    }
    if (tok.type == "word")
    {
        var run = [];
        var line = tok.line;
        while (global.cb_parse_pos < count && tokens[global.cb_parse_pos].type == "word")
        {
            array_push(run, tokens[global.cb_parse_pos].text);
            global.cb_parse_pos++;
        }
        // Allman: a lista do sub-comando pode vir na linha seguinte
        var save = global.cb_parse_pos;
        cb_skip_nl(tokens);
        if (global.cb_parse_pos < count && tokens[global.cb_parse_pos].type == "lbrack")
        {
            // palavra seguida de { = sub-comando
            if (run[0] == "if" || run[0] == "else" || run[0] == "while" || run[0] == "for")
            {
                cb_error("if/else/while/for não pode ser argumento", line);
            }
            var subArgs = cb_parse_arglist(tokens);
            return { kind: "cmd", node: { type: "cmd", path: run, args: subArgs, line: line, block: [], elseblock: [], assume_ok: false }, line: line };
        }
        global.cb_parse_pos = save;
        if (array_length(run) == 1)
        {
            // palavra sozinha = valor
            return { kind: "lit", value: cb_lit_value(run[0]), line: line };
        }
        cb_error("palavras demais sem { argumentos }: " + run[0], line);
        return undefined;
    }
    cb_error("valor inesperado '" + tok.text + "'", tok.line);
    global.cb_parse_pos++;
    return undefined;
}

/// Parseia (chave: valor, chave: valor, ...)
function cb_parse_struct(tokens)
{
    var count = array_length(tokens);
    var line = tokens[global.cb_parse_pos].line;
    global.cb_parse_pos++;
    var fields = [];
    while (true)
    {
        cb_skip_nl(tokens);
        if (global.cb_parse_pos >= count)
        {
            cb_error("struct sem fechamento )", 0);
            break;
        }
        var tok = tokens[global.cb_parse_pos];
        if (tok.type == "rparen")
        {
            global.cb_parse_pos++;
            break;
        }
        if (tok.type == "comma")
        {
            // tolera vírgula sobrando
            global.cb_parse_pos++;
            continue;
        }
        if (tok.type != "word" && tok.type != "str")
        {
            cb_error("nome de campo esperado no struct", tok.line);
            global.cb_parse_pos++;
            continue;
        }
        var name = tok.text;
        global.cb_parse_pos++;
        cb_skip_nl(tokens);
        if (global.cb_parse_pos >= count || tokens[global.cb_parse_pos].type != "colon")
        {
            cb_error("esperado : no campo " + name, tok.line);
            continue;
        }
        global.cb_parse_pos++;
        var value = cb_parse_value(tokens);
        if (value != undefined)
        {
            array_push(fields, { name: name, value: value });
        }
        if (global.cb_runtime.had_error)
        {
            break;
        }
        // separador ou fechamento
        cb_skip_nl(tokens);
        if (global.cb_parse_pos >= count)
        {
            cb_error("struct sem fechamento )", 0);
            break;
        }
        var after = tokens[global.cb_parse_pos];
        if (after.type == "comma")
        {
            global.cb_parse_pos++;
        }
        else
        {
            if (after.type != "rparen")
            {
                cb_error("esperado , ou ) no struct", after.line);
                global.cb_parse_pos++;
            }
        }
    }
    return { kind: "struct", fields: fields, line: line };
}

/// Parseia [item, item, ...]
function cb_parse_array(tokens)
{
    var count = array_length(tokens);
    var line = tokens[global.cb_parse_pos].line;
    global.cb_parse_pos++;
    var items = [];
    while (true)
    {
        cb_skip_nl(tokens);
        if (global.cb_parse_pos >= count)
        {
            cb_error("array sem fechamento ]", 0);
            break;
        }
        var tok = tokens[global.cb_parse_pos];
        if (tok.type == "rsquare")
        {
            global.cb_parse_pos++;
            break;
        }
        if (tok.type == "comma")
        {
            // tolera vírgula sobrando
            global.cb_parse_pos++;
            continue;
        }
        var item = cb_parse_value(tokens);
        if (item != undefined)
        {
            array_push(items, item);
        }
        if (global.cb_runtime.had_error)
        {
            break;
        }
        // separador ou fechamento
        cb_skip_nl(tokens);
        if (global.cb_parse_pos >= count)
        {
            cb_error("array sem fechamento ]", 0);
            break;
        }
        var after = tokens[global.cb_parse_pos];
        if (after.type == "comma")
        {
            global.cb_parse_pos++;
        }
        else
        {
            if (after.type != "rsquare")
            {
                cb_error("esperado , ou ] no array", after.line);
                global.cb_parse_pos++;
            }
        }
    }
    return { kind: "array", items: items, line: line };
}

/// ============================================================
/// Utilitários de execução
/// ============================================================

/// Junta o caminho do comando: [dummy, destroy] -> "dummy destroy"
function cb_join_path(path)
{
    var result = "";
    var i = 0;
    while (i < array_length(path))
    {
        if (i > 0)
        {
            result += " ";
        }
        result += path[i];
        i++;
    }
    return result;
}

/// Argumento seguro: existe ou erro com linha
function cb_need_arg(node, index)
{
    if (index < array_length(node.args))
    {
        return node.args[index];
    }
    cb_error("faltando argumento " + string(index + 1) + " em " + cb_join_path(node.path), node.line);
    return undefined;
}

/// Literal passa direto; sub-comando executa; struct/array são resolvidos
function cb_resolve_arg(arg)
{
    if (arg == undefined)
    {
        return 0;
    }
    if (arg.kind == "cmd")
    {
        return cb_exec_statement(arg.node);
    }
    if (arg.kind == "struct")
    {
        return cb_make_struct(arg);
    }
    if (arg.kind == "array")
    {
        return cb_make_array(arg);
    }
    return arg.value;
}

/// Resolve um nó de struct em struct real do GM
function cb_make_struct(arg)
{
    var result = {};
    var i = 0;
    while (i < array_length(arg.fields))
    {
        var field = arg.fields[i];
        result[$ field.name] = cb_resolve_arg(field.value);
        i++;
    }
    return result;
}

/// Resolve um nó de array em array real do GM
function cb_make_array(arg)
{
    var result = [];
    var i = 0;
    while (i < array_length(arg.items))
    {
        array_push(result, cb_resolve_arg(arg.items[i]));
        i++;
    }
    return result;
}

/// Cb não tem false/true: real != 0, "true"/"1", bool
function cb_truthy(value)
{
    if (is_undefined(value))
    {
        return false;
    }
    if (is_bool(value))
    {
        return value;
    }
    if (is_real(value))
    {
        return value != 0;
    }
    if (is_string(value))
    {
        return value == "true" || value == "1";
    }
    return value != noone;
}

/// Comandos que nunca recebem o prefixo do assume
function cb_is_control(word)
{
    return word == "if" || word == "else" || word == "while" || word == "for" || word == "break" || word == "continue" || word == "assume" || word == "assume-id" || word == "unassume-id";
}

/// ============================================================
/// Executor
/// ============================================================

/// Executa uma statement (cmd ou if) e devolve o valor do comando
function cb_exec_statement(node)
{
    var rt = global.cb_runtime;
    if (rt.had_error)
    {
        return 0;
    }
    if (node.type == "if")
    {
        return cb_exec_if(node);
    }
    if (node.type == "while")
    {
        return cb_exec_while(node);
    }
    if (node.type == "for")
    {
        return cb_exec_for(node);
    }
    var path = node.path;
    // assume: prefixa o comando assumido em statements de topo
    if (rt.assume_cmd != "" && node.assume_ok && array_length(path) > 0)
    {
        if (path[0] != rt.assume_cmd && !cb_is_control(path[0]))
        {
            array_insert(path, 0, rt.assume_cmd);
        }
    }
    // assume dummy / assume end
    if (array_length(path) == 2 && path[0] == "assume")
    {
        if (path[1] == "end")
        {
            rt.assume_cmd = "";
            rt.assume_id = -1;
        }
        else
        {
            rt.assume_cmd = path[1];
        }
        return 0;
    }
    // dummy set sprite / dummy set frame / ... (3 palavras)
    if (array_length(path) >= 2 && path[0] == "dummy" && path[1] == "set")
    {
        return cb_dummy_set(node);
    }
    var cmd = cb_join_path(path);
    switch (cmd)
    {
        case "quit":
            game_end();
            return 0;
        case "print":
        case "echo":
            return cb_cmd_echo(node);
        case "set":
            return cb_cmd_set(node);
        case "get":
            return cb_cmd_get(node);
        case "add":
            return cb_math(node, 1);
        case "sub":
            return cb_math(node, -1);
        case "step-divide":
        case "step_divide":
            return cb_cmd_step_divide(node);
        case "play-sound":
        case "play_sound":
            return cb_cmd_play_sound(node);
        case "assume":
            return cb_cmd_assume(node);
        case "assume-id":
            return cb_cmd_assume_id(node);
        case "unassume-id":
            rt.assume_id = -1;
            return 0;
        case "break":
            rt.break_flag = true;
            return 0;
        case "continue":
            rt.continue_flag = true;
            return 0;
        case "eq":
        case "ne":
        case "lt":
        case "le":
        case "gt":
        case "ge":
            return cb_compare(node, cmd);
        case "true":
            return true;
        case "false":
            return false;
        case "global set":
            return cb_cmd_global_set(node);
        case "global get":
            return cb_cmd_global_get(node);
        case "global chk":
            return cb_cmd_global_chk(node);
        case "dummy spawn":
        case "spawndummy":
            return cb_dummy_spawn(node);
        case "dummy destroy":
        case "destroydummy":
            return cb_dummy_destroy(node);
        case "dummy move":
        case "moveto":
            return cb_dummy_move(node);
        case "dummy lvar":
            return cb_dummy_lvar(node);
        case "set-sprite":
            return cb_dummy_set(node);
        case "dll-name":
            return cb_cmd_dll_name(node);
        case "dll-startup":
            rt.section = "dll";
            return 0;
        case "dll-cleanup":
            rt.section = "cleanup";
            return 0;
        case "global-def":
            return cb_global_def(node);
        case "dll-def":
            return cb_dll_def(node, true);
        case "dll-xdef":
            return cb_dll_def(node, false);
        case "dll-call":
            return cb_dll_call(node);
        case "dll-free":
            return cb_dll_free(node);
    }
    cb_error("comando desconhecido: " + cmd, node.line);
    return 0;
}

/// Roda os statements de um bloco
/// break: interrompe o bloco e o flag sobe até o loop mais próximo
/// continue: interrompe o bloco; o loop limpa o flag na próxima iteração
function cb_exec_block(list)
{
    var rt = global.cb_runtime;
    var i = 0;
    while (i < array_length(list) && !rt.had_error && !rt.break_flag && !rt.continue_flag)
    {
        cb_exec_statement(list[i]);
        i++;
    }
}

/// if: avalia a condição e roda o bloco certo
function cb_exec_if(node)
{
    var cond = node.condition;
    var value;
    if (array_length(cond.path) > 0)
    {
        value = cb_exec_statement(cond);
    }
    else
    {
        value = cb_resolve_arg(cond.args[0]);
    }
    var truthy = cb_truthy(value);
    if (truthy)
    {
        cb_exec_block(node.block);
    }
    else
    {
        cb_exec_block(node.elseblock);
    }
    return truthy;
}

/// while: repete o bloco enquanto a condição for verdadeira
function cb_exec_while(node)
{
    var rt = global.cb_runtime;
    var guard = 0;
    while (!rt.had_error)
    {
        var cond = node.condition;
        var value;
        if (array_length(cond.path) > 0)
        {
            value = cb_exec_statement(cond);
        }
        else
        {
            value = cb_resolve_arg(cond.args[0]);
        }
        if (!cb_truthy(value))
        {
            break;
        }
        cb_exec_block(node.block);
        if (rt.break_flag)
        {
            rt.break_flag = false;
            break;
        }
        rt.continue_flag = false;
        guard++;
        if (guard > CB_LOOP_LIMIT)
        {
            cb_error("while: passou de " + string(CB_LOOP_LIMIT) + " iterações (loop infinito?)", node.line);
            break;
        }
    }
    return 0;
}

/// for: conta a variável de início até fim (exclusivo), de passo em passo
function cb_exec_for(node)
{
    var rt = global.cb_runtime;
    if (array_length(node.args) < 2)
    {
        cb_error("for espera {início, fim, [passo]}", node.line);
        return 0;
    }
    var start = real(cb_resolve_arg(node.args[0]));
    var stop = real(cb_resolve_arg(node.args[1]));
    var step = 1;
    if (array_length(node.args) >= 3)
    {
        step = real(cb_resolve_arg(node.args[2]));
    }
    if (step == 0)
    {
        cb_error("for: passo não pode ser 0", node.line);
        return 0;
    }
    var guard = 0;
    var i = start;
    while (!rt.had_error && ((step > 0 && i < stop) || (step < 0 && i > stop)))
    {
        rt.vars[$ node.varname] = i;
        cb_exec_block(node.block);
        if (rt.break_flag)
        {
            rt.break_flag = false;
            break;
        }
        rt.continue_flag = false;
        i += step;
        guard++;
        if (guard > CB_LOOP_LIMIT)
        {
            cb_error("for: passou de " + string(CB_LOOP_LIMIT) + " iterações", node.line);
            break;
        }
    }
    return 0;
}

/// ============================================================
/// Comandos: vars, io, math
/// ============================================================

function cb_cmd_echo(node)
{
    var text = cb_resolve_arg(cb_need_arg(node, 0));
    show_debug_message("[Cb] " + string(text));
    return text;
}

function cb_cmd_set(node)
{
    var rt = global.cb_runtime;
    var name = cb_resolve_arg(cb_need_arg(node, 0));
    var value = cb_resolve_arg(cb_need_arg(node, 1));
    rt.vars[$ name] = value;
    return value;
}

function cb_cmd_get(node)
{
    var rt = global.cb_runtime;
    var name = cb_resolve_arg(cb_need_arg(node, 0));
    if (variable_struct_exists(rt.vars, name))
    {
        return rt.vars[$ name];
    }
    cb_error("variável inexistente: " + string(name), node.line);
    return 0;
}

function cb_math(node, sign)
{
    var a = cb_resolve_arg(cb_need_arg(node, 0));
    var b = cb_resolve_arg(cb_need_arg(node, 1));
    if (sign > 0)
    {
        return real(a) + real(b);
    }
    return real(a) - real(b);
}

/// eq/ne/lt/le/gt/ge {a, b} -> comparação
function cb_compare(node, op)
{
    var a = cb_resolve_arg(cb_need_arg(node, 0));
    var b = cb_resolve_arg(cb_need_arg(node, 1));
    switch (op)
    {
        case "eq":
            return a == b;
        case "ne":
            return a != b;
        case "lt":
            return a < b;
        case "le":
            return a <= b;
        case "gt":
            return a > b;
        case "ge":
            return a >= b;
    }
    return false;
}

function cb_cmd_step_divide(node)
{
    var rt = global.cb_runtime;
    rt.step_divide = cb_resolve_arg(cb_need_arg(node, 0));
    return rt.step_divide;
}

function cb_cmd_play_sound(node)
{
    var sound = cb_resolve_arg(cb_need_arg(node, 0));
    if (is_string(sound))
    {
        sound = asset_get_index(sound);
    }
    audio_play_sound(sound, 100, false);
    return 0;
}

/// ============================================================
/// Comandos: assume
/// ============================================================

function cb_cmd_assume(node)
{
    var rt = global.cb_runtime;
    rt.assume_cmd = string(cb_resolve_arg(cb_need_arg(node, 0)));
    return 0;
}

function cb_cmd_assume_id(node)
{
    var rt = global.cb_runtime;
    rt.assume_id = cb_resolve_arg(cb_need_arg(node, 0));
    return rt.assume_id;
}

/// ============================================================
/// Comandos: global
/// ============================================================

function cb_cmd_global_set(node)
{
    var name = cb_resolve_arg(cb_need_arg(node, 0));
    var value = cb_resolve_arg(cb_need_arg(node, 1));
    variable_global_set(name, value);
    return value;
}

function cb_cmd_global_get(node)
{
    var name = cb_resolve_arg(cb_need_arg(node, 0));
    if (variable_global_exists(name))
    {
        return variable_global_get(name);
    }
    cb_error("global inexistente: " + string(name), node.line);
    return 0;
}

function cb_cmd_global_chk(node)
{
    var name = cb_resolve_arg(cb_need_arg(node, 0));
    return variable_global_exists(name);
}

/// ============================================================
/// Comandos: dummy
/// ============================================================

/// Acha a instância do dummy pelo cb_dummy_id
function cb_find_dummy(wanted)
{
    var found = noone;
    with (obj_dummy_parent)
    {
        if (cb_dummy_id == wanted)
        {
            found = id;
            break;
        }
    }
    return found;
}

/// dummy spawn {id, type, x, y, layer} | com assume-id: {type, x, y, layer}
function cb_dummy_spawn(node)
{
    var rt = global.cb_runtime;
    var idx = 0;
    var dummyId;
    if (rt.assume_id != -1)
    {
        dummyId = rt.assume_id;
    }
    else
    {
        dummyId = cb_resolve_arg(cb_need_arg(node, 0));
        idx = 1;
    }
    var type = "object";
    if (idx < array_length(node.args))
    {
        type = string(cb_resolve_arg(node.args[idx]));
    }
    var xx = 0;
    if (idx + 1 < array_length(node.args))
    {
        xx = cb_resolve_arg(node.args[idx + 1]);
    }
    var yy = 0;
    if (idx + 2 < array_length(node.args))
    {
        yy = cb_resolve_arg(node.args[idx + 2]);
    }
    var layer = "Instances";
    if (idx + 3 < array_length(node.args))
    {
        layer = cb_resolve_arg(node.args[idx + 3]);
    }
    var obj = obj_dummy_parent;
    if (type == "widget")
    {
        var widget = asset_get_index("obj_dummy_widget");
        if (widget != -1)
        {
            obj = widget;
        }
    }
    var inst = instance_create_layer(xx, yy, layer, obj);
    inst.cb_dummy_id = dummyId;
    // (variáveis): campos do struct viram variáveis de instância do dummy
    if (idx + 4 < array_length(node.args))
    {
        var extra = cb_resolve_arg(node.args[idx + 4]);
        if (is_struct(extra))
        {
            var names = variable_struct_names(extra);
            var i = 0;
            while (i < array_length(names))
            {
                variable_instance_set(inst, names[i], variable_struct_get(extra, names[i]));
                i++;
            }
        }
    }
    return inst;
}

/// dummy destroy {id} | com assume-id: destroy (sem argumentos)
function cb_dummy_destroy(node)
{
    var rt = global.cb_runtime;
    var dummyId;
    if (array_length(node.args) > 0)
    {
        dummyId = cb_resolve_arg(node.args[0]);
    }
    else
    {
        if (rt.assume_id != -1)
        {
            dummyId = rt.assume_id;
        }
        else
        {
            cb_error("dummy destroy: informe o id", node.line);
            return 0;
        }
    }
    var dummy = cb_find_dummy(dummyId);
    if (dummy == noone)
    {
        cb_error("dummy inexistente: " + string(dummyId), node.line);
        return 0;
    }
    instance_destroy(dummy);
    return 0;
}

/// dummy move {id, x, y} | com assume-id: {x, y}
function cb_dummy_move(node)
{
    var rt = global.cb_runtime;
    var idx = 0;
    var dummyId;
    if (rt.assume_id != -1 && array_length(node.args) < 3)
    {
        dummyId = rt.assume_id;
    }
    else
    {
        dummyId = cb_resolve_arg(cb_need_arg(node, 0));
        idx = 1;
    }
    var xx = cb_resolve_arg(cb_need_arg(node, idx));
    var yy = cb_resolve_arg(cb_need_arg(node, idx + 1));
    var dummy = cb_find_dummy(dummyId);
    if (dummy == noone)
    {
        cb_error("dummy inexistente: " + string(dummyId), node.line);
        return 0;
    }
    dummy.x = xx;
    dummy.y = yy;
    return 0;
}

/// dummy lvar {id, name, value} | com assume-id: {name, value}
function cb_dummy_lvar(node)
{
    var rt = global.cb_runtime;
    var idx = 0;
    var dummyId;
    if (rt.assume_id != -1 && array_length(node.args) < 3)
    {
        dummyId = rt.assume_id;
    }
    else
    {
        dummyId = cb_resolve_arg(cb_need_arg(node, 0));
        idx = 1;
    }
    var name = cb_resolve_arg(cb_need_arg(node, idx));
    var value = cb_resolve_arg(cb_need_arg(node, idx + 1));
    var dummy = cb_find_dummy(dummyId);
    if (dummy == noone)
    {
        cb_error("dummy inexistente: " + string(dummyId), node.line);
        return 0;
    }
    variable_instance_set(dummy, name, value);
    return value;
}

/// dummy set {id, cmd, valor}
/// dummy set sprite {id, valor} ... (subcomando no caminho)
/// com assume-id: dummy set frame {valor}
/// alias antigo: set-sprite {id, sprite}
function cb_dummy_set(node)
{
    var rt = global.cb_runtime;
    var sub = "";
    var idArg = undefined;
    var valueArg = undefined;
    if (cb_join_path(node.path) == "set-sprite")
    {
        sub = "sprite";
        idArg = node.args[0];
        valueArg = node.args[1];
    }
    else
    {
        if (array_length(node.path) == 3)
        {
            // dummy set sprite / dummy set frame / ...
            sub = node.path[2];
            if (array_length(node.args) == 1 && rt.assume_id != -1)
            {
                valueArg = node.args[0];
                idArg = { kind: "lit", value: rt.assume_id, line: node.line };
            }
            else
            {
                idArg = node.args[0];
                valueArg = node.args[1];
            }
        }
        else
        {
            // dummy set {id, cmd, valor}
            sub = string(cb_resolve_arg(node.args[1]));
            idArg = node.args[0];
            valueArg = node.args[2];
        }
    }
    var dummyId = cb_resolve_arg(idArg);
    var value = cb_resolve_arg(valueArg);
    var dummy = cb_find_dummy(dummyId);
    if (dummy == noone)
    {
        cb_error("dummy inexistente: " + string(dummyId), node.line);
        return 0;
    }
    switch (sub)
    {
        case "sprite":
            if (is_string(value))
            {
                dummy.sprite_index = asset_get_index(value);
            }
            else
            {
                dummy.sprite_index = value;
            }
            break;
        case "frame":
            dummy.image_index = value;
            break;
        case "alpha":
            dummy.image_alpha = value;
            break;
        case "scale-x":
            dummy.image_xscale = value;
            break;
        case "scale-y":
            dummy.image_yscale = value;
            break;
        case "focus-x":
            // origem horizontal: guardada para o draw do TBOS usar como offset
            dummy.focus_x = value;
            break;
        case "focus-y":
            dummy.focus_y = value;
            break;
        default:
            cb_error("dummy set: subcomando desconhecido: " + sub, node.line);
            break;
    }
    return value;
}

/// ============================================================
/// Comandos: DLL
/// ============================================================

function cb_cmd_dll_name(node)
{
    var rt = global.cb_runtime;
    rt.dll_path = string(cb_resolve_arg(cb_need_arg(node, 0)));
    return rt.dll_path;
}

/// global-def {nome, dll-def {...}} -> cria a global com o handle
function cb_global_def(node)
{
    var name = cb_resolve_arg(cb_need_arg(node, 0));
    var value = cb_resolve_arg(cb_need_arg(node, 1));
    variable_global_set(name, value);
    return value;
}

/// dll-def {nome, convenção, retorno, nargs, tipos...} (usa a dll do manifesto)
/// dll-xdef {dll, nome, convenção, retorno, nargs, tipos...} (dll explícita)
function cb_dll_def(node, useRuntimeDll)
{
    var rt = global.cb_runtime;
    var base = 0;
    var dll;
    if (useRuntimeDll)
    {
        dll = rt.dll_path;
    }
    else
    {
        dll = string(cb_resolve_arg(cb_need_arg(node, 0)));
        base = 1;
    }
    var fname = string(cb_resolve_arg(cb_need_arg(node, base)));
    var calltype = cb_map_calltype(string(cb_resolve_arg(cb_need_arg(node, base + 1))));
    var restype = cb_map_type(string(cb_resolve_arg(cb_need_arg(node, base + 2))));
    var argnum = real(cb_resolve_arg(cb_need_arg(node, base + 3)));
    var types = [];
    var i = 0;
    while (i < argnum)
    {
        array_push(types, cb_map_type(string(cb_resolve_arg(cb_need_arg(node, base + 4 + i)))));
        i++;
    }
    return cb_define_external(dll, fname, calltype, restype, argnum, types);
}

/// Armadilha do GM: external_define não aceita array -> dispatch por arity (0 a 10)
function cb_define_external(dll, fname, calltype, restype, argnum, types)
{
    switch (argnum)
    {
        case 0:
            return external_define(dll, fname, calltype, restype, 0);
        case 1:
            return external_define(dll, fname, calltype, restype, 1, types[0]);
        case 2:
            return external_define(dll, fname, calltype, restype, 2, types[0], types[1]);
        case 3:
            return external_define(dll, fname, calltype, restype, 3, types[0], types[1], types[2]);
        case 4:
            return external_define(dll, fname, calltype, restype, 4, types[0], types[1], types[2], types[3]);
        case 5:
            return external_define(dll, fname, calltype, restype, 5, types[0], types[1], types[2], types[3], types[4]);
        case 6:
            return external_define(dll, fname, calltype, restype, 6, types[0], types[1], types[2], types[3], types[4], types[5]);
        case 7:
            return external_define(dll, fname, calltype, restype, 7, types[0], types[1], types[2], types[3], types[4], types[5], types[6]);
        case 8:
            return external_define(dll, fname, calltype, restype, 8, types[0], types[1], types[2], types[3], types[4], types[5], types[6], types[7]);
        case 9:
            return external_define(dll, fname, calltype, restype, 9, types[0], types[1], types[2], types[3], types[4], types[5], types[6], types[7], types[8]);
        case 10:
            return external_define(dll, fname, calltype, restype, 10, types[0], types[1], types[2], types[3], types[4], types[5], types[6], types[7], types[8], types[9]);
    }
    cb_error("dll-def: número de argumentos fora do intervalo 0 a 10: " + string(argnum), 0);
    return -1;
}

/// dll-call {global-com-handle, args...}
/// O primeiro argumento pode ser o nome da global OU um sub-comando
function cb_dll_call(node)
{
    var first = cb_need_arg(node, 0);
    var handle;
    if (first.kind == "cmd")
    {
        handle = cb_exec_statement(first.node);
    }
    else
    {
        var name = string(first.value);
        if (variable_global_exists(name))
        {
            handle = variable_global_get(name);
        }
        else
        {
            cb_error("dll-call: global inexistente: " + name, node.line);
            return 0;
        }
    }
    var vals = [];
    var i = 1;
    while (i < array_length(node.args))
    {
        array_push(vals, cb_resolve_arg(node.args[i]));
        i++;
    }
    return cb_call_handle(handle, vals);
}

/// Armadilha do GM: external_call também exige dispatch por arity (0 a 10)
function cb_call_handle(handle, vals)
{
    switch (array_length(vals))
    {
        case 0:
            return external_call(handle);
        case 1:
            return external_call(handle, vals[0]);
        case 2:
            return external_call(handle, vals[0], vals[1]);
        case 3:
            return external_call(handle, vals[0], vals[1], vals[2]);
        case 4:
            return external_call(handle, vals[0], vals[1], vals[2], vals[3]);
        case 5:
            return external_call(handle, vals[0], vals[1], vals[2], vals[3], vals[4]);
        case 6:
            return external_call(handle, vals[0], vals[1], vals[2], vals[3], vals[4], vals[5]);
        case 7:
            return external_call(handle, vals[0], vals[1], vals[2], vals[3], vals[4], vals[5], vals[6]);
        case 8:
            return external_call(handle, vals[0], vals[1], vals[2], vals[3], vals[4], vals[5], vals[6], vals[7]);
        case 9:
            return external_call(handle, vals[0], vals[1], vals[2], vals[3], vals[4], vals[5], vals[6], vals[7], vals[8]);
        case 10:
            return external_call(handle, vals[0], vals[1], vals[2], vals[3], vals[4], vals[5], vals[6], vals[7], vals[8], vals[9]);
    }
    cb_error("dll-call: número de argumentos fora do intervalo 0 a 10", 0);
    return 0;
}

/// dll-free {global-com-handle}
function cb_dll_free(node)
{
    var first = cb_need_arg(node, 0);
    var handle;
    if (first.kind == "cmd")
    {
        handle = cb_exec_statement(first.node);
    }
    else
    {
        var name = string(first.value);
        if (variable_global_exists(name))
        {
            handle = variable_global_get(name);
        }
        else
        {
            cb_error("dll-free: global inexistente: " + name, node.line);
            return 0;
        }
    }
    external_free(handle);
    return 0;
}

/// real/string -> ty_real/ty_string
function cb_map_type(word)
{
    switch (word)
    {
        case "real":
            return ty_real;
        case "string":
            return ty_string;
    }
    cb_error("tipo desconhecido: " + word, 0);
    return ty_real;
}

/// cdecl/stdcall -> dll_cdecl/dll_stdcall
function cb_map_calltype(word)
{
    switch (word)
    {
        case "cdecl":
            return dll_cdecl;
        case "stdcall":
            return dll_stdcall;
    }
    cb_error("convenção desconhecida: " + word, 0);
    return dll_cdecl;
}

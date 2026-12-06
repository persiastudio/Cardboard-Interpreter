// Cria o textfield (x, y, w, h)
tf = tb_textfield_create(x, y + 600, 600, 32,fnt_carlito_12);

tf.text = "";
tf.caret = string_length(tf.text);
tf.select_start = tf.caret;
tf.select_end   = tf.caret;

// Defina a fonte usada na barra
tf_color = Primary;
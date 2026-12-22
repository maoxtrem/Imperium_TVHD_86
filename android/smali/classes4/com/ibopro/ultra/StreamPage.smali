.class public Lcom/ibopro/ultra/StreamPage;
.super Ljava/lang/Object;


# direct methods
.method public static read(Lcom/ibopro/ultra/apk;)V
    .registers 11

    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    if-eq v0, v1, :cond_1cf

    :try_start_a
    iget v0, p0, Lcom/ibopro/ultra/apk;->task:I

    const v1, 0x2

    if-eq v0, v1, :cond_16

    const v1, 0x0

    iput v1, p0, Lcom/ibopro/ultra/apk;->index:I

    :cond_16
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->names:Ljava/util/ArrayList;

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->urls:Ljava/util/ArrayList;

    iget v2, p0, Lcom/ibopro/ultra/apk;->index:I

    if-eqz v2, :cond_32

    const-string v5, "\u2039   P\u00e1gina anterior"

    invoke-virtual {v0, v5}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const-string v5, "prev"

    invoke-virtual {v1, v5}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_32
    iget-object v1, p0, Lcom/ibopro/ultra/apk;->current:Ljava/lang/String;

    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, v1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v3

    const v1, 0x7530

    invoke-virtual {v3, v1}, Ljava/net/URLConnection;->setConnectTimeout(I)V

    const v1, 0xea60

    invoke-virtual {v3, v1}, Ljava/net/URLConnection;->setReadTimeout(I)V

    const-string v1, "User-Agent"

    const-string v4, "Imperium TVHD/53"

    invoke-virtual {v3, v1, v4}, Ljava/net/URLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v3}, Ljava/net/URLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v1

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->input:Ljava/io/InputStream;

    const-string v3, "UTF-8"

    new-instance v6, Ljava/io/InputStreamReader;

    invoke-direct {v6, v1, v3}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V

    new-instance v0, Ljava/io/BufferedReader;

    invoke-direct {v0, v6}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V

    const-string v4, "Canal"

    const v3, 0x0

    :cond_67
    invoke-virtual {v0}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v5

    if-eqz v5, :cond_1b6

    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    const-string v6, "#EXT-X-"

    invoke-virtual {v5, v6}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_1ae

    const-string v6, "#EXTINF"

    invoke-virtual {v5, v6}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_93

    const v6, 0x2c

    invoke-virtual {v5, v6}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v6

    add-int/lit8 v6, v6, 0x1

    invoke-virtual {v5, v6}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v4

    const v7, 0x0

    if-eqz v7, :cond_67

    :cond_93
    const-string v6, "http://"

    invoke-virtual {v5, v6}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_a3

    const-string v6, "https://"

    invoke-virtual {v5, v6}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_67

    :cond_a3
    iget v9, p0, Lcom/ibopro/ultra/apk;->category:I

    if-eqz v9, :cond_169

    const v6, 0x4

    if-ne v9, v6, :cond_11d

    invoke-virtual {v4}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;

    move-result-object v7

    const-string v6, "sport"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "deport"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "espn"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "f\u00fatbol"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "futbol"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "liga"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "nba"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "nfl"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "bein"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "dazn"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "tennis"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "fox dep"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const-string v6, "ufc"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_169

    const v7, 0x0

    if-eqz v7, :cond_162

    :cond_11d
    invoke-virtual {v5}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;

    move-result-object v7

    const-string v6, "/series/"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_153

    const-string v6, "/movie/"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_15d

    const-string v6, ".mp4"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_15d

    const-string v6, ".mkv"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_15d

    const-string v6, ".avi"

    invoke-virtual {v7, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_15d

    const v6, 0x1

    if-eq v9, v6, :cond_169

    const v7, 0x0

    if-eqz v7, :cond_162

    :cond_153
    const v6, 0x3

    if-eq v9, v6, :cond_169

    const v7, 0x0

    if-eqz v7, :cond_162

    :cond_15d
    const v6, 0x2

    if-eq v9, v6, :cond_169

    :cond_162
    :goto_162
    const-string v4, "Canal"

    const v7, 0x0

    if-eqz v7, :cond_67

    :cond_169
    invoke-virtual {v4}, Ljava/lang/String;->length()I

    move-result v6

    const v7, 0x3e80

    if-gt v6, v7, :cond_162

    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v6

    const v7, 0x3e80

    if-gt v6, v7, :cond_162

    if-eqz v2, :cond_18b

    add-int/lit8 v3, v3, 0x1

    const v6, 0xc8

    if-ne v3, v6, :cond_162

    add-int/lit8 v2, v2, -0x1

    const v3, 0x0

    goto/16 :goto_162

    :cond_18b
    const v6, 0xc8

    if-eq v3, v6, :cond_19e

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->names:Ljava/util/ArrayList;

    invoke-virtual {v6, v4}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->urls:Ljava/util/ArrayList;

    invoke-virtual {v6, v5}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    add-int/lit8 v3, v3, 0x1

    goto/16 :goto_162

    :cond_19e
    iget-object v6, p0, Lcom/ibopro/ultra/apk;->names:Ljava/util/ArrayList;

    const-string v5, "P\u00e1gina siguiente   \u203a"

    invoke-virtual {v6, v5}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->urls:Ljava/util/ArrayList;

    const-string v5, "next"

    invoke-virtual {v6, v5}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    goto/16 :goto_1b6

    :cond_1ae
    invoke-virtual {v0}, Ljava/io/BufferedReader;->close()V

    const v0, 0x4

    goto/16 :goto_1c9

    :cond_1b6
    :goto_1b6
    invoke-virtual {v0}, Ljava/io/BufferedReader;->close()V

    if-eqz v3, :cond_1c0

    const v0, 0x3

    goto/16 :goto_1c9

    :cond_1c0
    const v0, 0x5

    goto/16 :goto_1c9
    :try_end_1c5
    .catchall {:try_start_a .. :try_end_1c5} :catchall_1c5

    :catchall_1c5
    move-exception v0

    const v0, 0x6

    :goto_1c9
    iput v0, p0, Lcom/ibopro/ultra/apk;->task:I

    invoke-virtual {p0, p0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void

    :cond_1cf
    iget v0, p0, Lcom/ibopro/ultra/apk;->task:I

    const v1, 0x0

    iput v1, p0, Lcom/ibopro/ultra/apk;->task:I

    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    move-result v2

    if-nez v2, :cond_264

    const v1, 0x3

    if-ne v0, v1, :cond_211

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->names:Ljava/util/ArrayList;

    const v1, 0x1090003

    new-instance v2, Landroid/widget/ArrayAdapter;

    invoke-direct {v2, p0, v1, v0}, Landroid/widget/ArrayAdapter;-><init>(Landroid/content/Context;ILjava/util/List;)V

    iget-object v3, p0, Lcom/ibopro/ultra/apk;->urls:Ljava/util/ArrayList;

    const-string v8, "Modo compatible \u00b7 Selecciona un t\u00edtulo."

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iput-object v3, p0, Lcom/ibopro/ultra/apk;->links:Ljava/util/ArrayList;

    const v4, 0x0

    iput v4, p0, Lcom/ibopro/ultra/apk;->mode:I

    new-instance v4, Landroid/app/AlertDialog$Builder;

    invoke-direct {v4, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v5, "Imperium TVHD"

    invoke-virtual {v4, v5}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    invoke-virtual {v4, v2, p0}, Landroid/app/AlertDialog$Builder;->setAdapter(Landroid/widget/ListAdapter;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    invoke-virtual {v4}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    return-void

    :cond_211
    const v1, 0x4

    if-ne v0, v1, :cond_246

    iget-object v1, p0, Lcom/ibopro/ultra/apk;->current:Ljava/lang/String;

    const v2, 0x1030007

    new-instance v0, Landroid/app/Dialog;

    invoke-direct {v0, p0, v2}, Landroid/app/Dialog;-><init>(Landroid/content/Context;I)V

    new-instance v3, Landroid/widget/VideoView;

    invoke-direct {v3, p0}, Landroid/widget/VideoView;-><init>(Landroid/content/Context;)V

    new-instance v4, Landroid/widget/MediaController;

    invoke-direct {v4, p0}, Landroid/widget/MediaController;-><init>(Landroid/content/Context;)V

    invoke-virtual {v3, v4}, Landroid/widget/VideoView;->setMediaController(Landroid/widget/MediaController;)V

    invoke-virtual {v0, v3}, Landroid/app/Dialog;->setContentView(Landroid/view/View;)V

    invoke-virtual {v0}, Landroid/app/Dialog;->show()V

    invoke-virtual {v3, v1}, Landroid/widget/VideoView;->setVideoPath(Ljava/lang/String;)V

    invoke-virtual {v3}, Landroid/widget/VideoView;->start()V

    const-string v8, "Pulsa Atr\u00e1s para volver al men\u00fa."

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void

    :cond_246
    const v1, 0x5

    if-ne v0, v1, :cond_258

    const-string v8, "Sin contenido en esta secci\u00f3n. Prueba Listas."

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void

    :cond_258
    const-string v8, "E53-R \u00b7 No se pudo leer la lista del proveedor."

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    :cond_264
    return-void
.end method

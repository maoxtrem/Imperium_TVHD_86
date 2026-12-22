.class public Lcom/ibopro/ultra/App;
.super Lcom/ibopro/ultra/apk;
.source "App.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/ibopro/ultra/App$Item;
    }
.end annotation


# static fields
.field static names:[Ljava/lang/String;


# instance fields
.field closed:Z

.field volatile generation:I

.field local:Ljava/lang/String;

.field offline:Z

.field panel:Ljava/lang/String;

.field prefs:Landroid/content/SharedPreferences;


# direct methods
.method static constructor <clinit>()V
    .registers 5

    .line 89
    const-string v0, "Series"

    const-string v1, "Deportes"

    const-string v2, "Mi lista"

    const-string v3, "En vivo"

    const-string v4, "Pel\u00edculas"

    filled-new-array {v2, v3, v4, v0, v1}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/ibopro/ultra/App;->names:[Ljava/lang/String;

    return-void
.end method

.method public constructor <init>()V
    .registers 2

    .line 4
    invoke-direct {p0}, Lcom/ibopro/ultra/apk;-><init>()V

    .line 5
    const-string v0, ""

    iput-object v0, p0, Lcom/ibopro/ultra/App;->local:Ljava/lang/String;

    const-string v0, ""

    iput-object v0, p0, Lcom/ibopro/ultra/App;->panel:Ljava/lang/String;

    .line 4
    return-void
.end method

.method static synthetic access$0(Lcom/ibopro/ultra/App;Landroid/view/View;)V
    .registers 2

    .line 1
    invoke-super {p0, p1}, Lcom/ibopro/ultra/apk;->onClick(Landroid/view/View;)V

    return-void
.end method

.method static synthetic lambda$11(Landroid/app/Dialog;Landroid/media/MediaPlayer;)V
    .registers 2

    .line 140
    invoke-virtual {p0}, Landroid/app/Dialog;->dismiss()V

    return-void
.end method

.method static synthetic lambda$12(Landroid/widget/VideoView;Landroid/widget/ListView;[ILandroid/content/DialogInterface;)V
    .registers 4

    .line 141
    invoke-virtual {p0}, Landroid/widget/VideoView;->stopPlayback()V

    invoke-virtual {p1}, Landroid/widget/ListView;->requestFocus()Z

    const/4 p0, 0x0

    aget p0, p2, p0

    invoke-virtual {p1, p0}, Landroid/widget/ListView;->setSelection(I)V

    return-void
.end method

.method static synthetic lambda$13(Landroid/app/Dialog;Landroid/widget/VideoView;[ILjava/util/ArrayList;Ljava/lang/Runnable;Landroid/content/DialogInterface;ILandroid/view/KeyEvent;)Z
    .registers 15

    .line 143
    const/16 p5, 0x14

    const/4 v0, 0x1

    const/4 v1, 0x0

    if-eq p6, p5, :cond_c

    const/16 p5, 0xa7

    if-eq p6, p5, :cond_c

    const/4 p5, 0x0

    goto :goto_d

    :cond_c
    const/4 p5, 0x1

    :goto_d
    const/16 v2, 0x13

    if-eq p6, v2, :cond_17

    const/16 v2, 0xa6

    if-eq p6, v2, :cond_17

    const/4 v2, 0x0

    goto :goto_18

    :cond_17
    const/4 v2, 0x1

    :goto_18
    const/16 v3, 0x17

    if-eq p6, v3, :cond_26

    const/16 v3, 0x42

    if-eq p6, v3, :cond_26

    const/16 v3, 0x55

    if-eq p6, v3, :cond_26

    const/4 v3, 0x0

    goto :goto_27

    :cond_26
    const/4 v3, 0x1

    :goto_27
    const/16 v4, 0x15

    const/16 v5, 0x16

    if-eq p6, v4, :cond_31

    if-eq p6, v5, :cond_31

    const/4 v4, 0x0

    goto :goto_32

    :cond_31
    const/4 v4, 0x1

    .line 144
    :goto_32
    const/4 v6, 0x4

    if-nez p5, :cond_3e

    if-nez v2, :cond_3e

    if-nez v3, :cond_3e

    if-nez v4, :cond_3e

    if-eq p6, v6, :cond_3e

    return v1

    .line 145
    :cond_3e
    invoke-virtual {p7}, Landroid/view/KeyEvent;->getAction()I

    move-result v2

    if-nez v2, :cond_93

    invoke-virtual {p7}, Landroid/view/KeyEvent;->getRepeatCount()I

    move-result p7

    if-nez p7, :cond_93

    .line 146
    if-ne p6, v6, :cond_50

    invoke-virtual {p0}, Landroid/app/Dialog;->dismiss()V

    goto :goto_93

    .line 147
    :cond_50
    if-eqz v3, :cond_60

    invoke-virtual {p1}, Landroid/widget/VideoView;->isPlaying()Z

    move-result p0

    if-eqz p0, :cond_5c

    invoke-virtual {p1}, Landroid/widget/VideoView;->pause()V

    goto :goto_93

    :cond_5c
    invoke-virtual {p1}, Landroid/widget/VideoView;->start()V

    goto :goto_93

    .line 148
    :cond_60
    if-eqz v4, :cond_7c

    invoke-virtual {p1}, Landroid/widget/VideoView;->getDuration()I

    move-result p0

    if-lez p0, :cond_93

    invoke-virtual {p1}, Landroid/widget/VideoView;->getCurrentPosition()I

    move-result p0

    if-ne p6, v5, :cond_71

    const/16 p2, 0x2710

    goto :goto_73

    :cond_71
    const/16 p2, -0x2710

    :goto_73
    add-int/2addr p0, p2

    invoke-static {v1, p0}, Ljava/lang/Math;->max(II)I

    move-result p0

    invoke-virtual {p1, p0}, Landroid/widget/VideoView;->seekTo(I)V

    goto :goto_93

    .line 149
    :cond_7c
    aget p0, p2, v1

    if-eqz p5, :cond_82

    const/4 p1, 0x1

    goto :goto_83

    :cond_82
    const/4 p1, -0x1

    :goto_83
    add-int/2addr p0, p1

    invoke-virtual {p3}, Ljava/util/ArrayList;->size()I

    move-result p1

    add-int/2addr p0, p1

    invoke-virtual {p3}, Ljava/util/ArrayList;->size()I

    move-result p1

    rem-int/2addr p0, p1

    aput p0, p2, v1

    invoke-interface {p4}, Ljava/lang/Runnable;->run()V

    .line 150
    :cond_93
    :goto_93
    return v0
.end method


# virtual methods
.method checkVideo()V
    .registers 9

    .line 29
    :try_start_0
    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->getCacheDir()Ljava/io/File;

    move-result-object v1

    const-string v2, "check64.mp4"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    :try_end_b
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_b} :catch_73

    .line 30
    const/4 v1, 0x0

    :try_start_c
    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v2

    const-string v3, "check.mp4"

    invoke-virtual {v2, v3}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v2
    :try_end_16
    .catchall {:try_start_c .. :try_end_16} :catchall_69

    :try_start_16
    new-instance v3, Ljava/io/FileOutputStream;

    invoke-direct {v3, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_1b
    .catchall {:try_start_16 .. :try_end_1b} :catchall_59

    .line 31
    const/16 v4, 0x4000

    :try_start_1d
    new-array v4, v4, [B

    :goto_1f
    invoke-virtual {v2, v4}, Ljava/io/InputStream;->read([B)I

    move-result v5
    :try_end_23
    .catchall {:try_start_1d .. :try_end_23} :catchall_53

    const/4 v6, -0x1

    const/4 v7, 0x0

    if-ne v5, v6, :cond_4f

    .line 32
    :try_start_27
    invoke-virtual {v3}, Ljava/io/FileOutputStream;->close()V
    :try_end_2a
    .catchall {:try_start_27 .. :try_end_2a} :catchall_59

    if-eqz v2, :cond_2f

    :try_start_2c
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_2f
    .catchall {:try_start_2c .. :try_end_2f} :catchall_69

    .line 33
    :cond_2f
    :try_start_2f
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    new-instance v2, Lcom/ibopro/ultra/App$Item;

    const-string v3, "Prueba local \u00b7 Sin conexi\u00f3n al panel"

    invoke-static {v0}, Landroid/net/Uri;->fromFile(Ljava/io/File;)Landroid/net/Uri;

    move-result-object v0

    invoke-virtual {v0}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v2, v3, v0}, Lcom/ibopro/ultra/App$Item;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 34
    new-instance v0, Landroid/widget/ListView;

    invoke-direct {v0, p0}, Landroid/widget/ListView;-><init>(Landroid/content/Context;)V

    invoke-virtual {p0, v1, v0, v7}, Lcom/ibopro/ultra/App;->play(Ljava/util/ArrayList;Landroid/widget/ListView;I)V
    :try_end_4e
    .catch Ljava/lang/Exception; {:try_start_2f .. :try_end_4e} :catch_73

    .line 35
    goto :goto_79

    .line 31
    :cond_4f
    :try_start_4f
    invoke-virtual {v3, v4, v7, v5}, Ljava/io/FileOutputStream;->write([BII)V
    :try_end_52
    .catchall {:try_start_4f .. :try_end_52} :catchall_53

    goto :goto_1f

    .line 32
    :catchall_53
    move-exception v0

    move-object v1, v0

    :try_start_55
    invoke-virtual {v3}, Ljava/io/FileOutputStream;->close()V

    throw v1
    :try_end_59
    .catchall {:try_start_55 .. :try_end_59} :catchall_59

    :catchall_59
    move-exception v0

    if-nez v1, :cond_5e

    move-object v1, v0

    goto :goto_63

    :cond_5e
    if-eq v1, v0, :cond_63

    :try_start_60
    invoke-virtual {v1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_63
    :goto_63
    if-eqz v2, :cond_68

    invoke-virtual {v2}, Ljava/io/InputStream;->close()V

    :cond_68
    throw v1
    :try_end_69
    .catchall {:try_start_60 .. :try_end_69} :catchall_69

    :catchall_69
    move-exception v0

    if-eqz v1, :cond_72

    if-eq v1, v0, :cond_71

    :try_start_6e
    invoke-virtual {v1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_71
    move-object v0, v1

    :cond_72
    throw v0
    :try_end_73
    .catch Ljava/lang/Exception; {:try_start_6e .. :try_end_73} :catch_73

    .line 35
    :catch_73
    move-exception v0

    const-string v0, "No se pudo abrir el video de prueba."

    invoke-virtual {p0, v0}, Lcom/ibopro/ultra/App;->note(Ljava/lang/String;)V

    .line 36
    :goto_79
    return-void
.end method

.method compat()Z
    .registers 3

    .line 6
    sget-object v0, Landroid/os/Build;->CPU_ABI:Ljava/lang/String;

    const-string v1, "x86"

    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_c

    const/4 v0, 0x0

    return v0

    :cond_c
    const/4 v0, 0x1

    return v0
.end method

.method public dispatchKeyEvent(Landroid/view/KeyEvent;)Z
    .registers 6

    .line 16
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getKeyCode()I

    move-result v0

    .line 17
    iget-object v1, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    if-eqz v1, :cond_4b

    iget-object v1, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    invoke-virtual {v1}, Landroid/widget/EditText;->hasFocus()Z

    move-result v1

    if-eqz v1, :cond_4b

    iget v1, p0, Lcom/ibopro/ultra/App;->page:I

    const/4 v2, 0x1

    if-ne v1, v2, :cond_4b

    .line 18
    const/16 v1, 0x13

    if-eq v0, v1, :cond_29

    const/16 v3, 0x17

    if-eq v0, v3, :cond_21

    const/16 v3, 0x42

    if-ne v0, v3, :cond_4b

    :cond_21
    iget-object v3, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    invoke-virtual {v3}, Landroid/widget/EditText;->length()I

    move-result v3

    if-lez v3, :cond_4b

    .line 19
    :cond_29
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v3

    if-nez v3, :cond_4a

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getRepeatCount()I

    move-result p1

    if-nez p1, :cond_4a

    .line 20
    if-ne v0, v1, :cond_47

    iget-object p1, p0, Lcom/ibopro/ultra/App;->manual:Landroid/widget/Button;

    invoke-virtual {p1}, Landroid/widget/Button;->requestFocus()Z

    iget-object p1, p0, Lcom/ibopro/ultra/App;->manual:Landroid/widget/Button;

    invoke-virtual {p1, v2}, Landroid/widget/Button;->setFocusableInTouchMode(Z)V

    iget-object p1, p0, Lcom/ibopro/ultra/App;->manual:Landroid/widget/Button;

    invoke-virtual {p1}, Landroid/widget/Button;->requestFocus()Z

    goto :goto_4a

    .line 21
    :cond_47
    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->readLink()V

    .line 22
    :cond_4a
    :goto_4a
    return v2

    .line 25
    :cond_4b
    invoke-super {p0, p1}, Lcom/ibopro/ultra/apk;->dispatchKeyEvent(Landroid/view/KeyEvent;)Z

    move-result p1

    return p1
.end method

.method synthetic lambda$0$com-ibopro-ultra-App(Landroid/widget/TextView;ILandroid/view/KeyEvent;)Z
    .registers 4

    .line 12
    const/4 p1, 0x6

    if-ne p2, p1, :cond_8

    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->readLink()V

    const/4 p1, 0x1

    return p1

    :cond_8
    const/4 p1, 0x0

    return p1
.end method

.method synthetic lambda$1$com-ibopro-ultra-App(Landroid/content/DialogInterface;I)V
    .registers 3

    .line 62
    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->checkVideo()V

    return-void
.end method

.method synthetic lambda$10$com-ibopro-ultra-App(Landroid/app/Dialog;Landroid/media/MediaPlayer;II)Z
    .registers 5

    .line 139
    invoke-virtual {p1}, Landroid/app/Dialog;->dismiss()V

    const-string p1, "No se pudo reproducir el t\u00edtulo. Prueba otro canal."

    const/4 p2, 0x1

    invoke-static {p0, p1, p2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    return p2
.end method

.method synthetic lambda$2$com-ibopro-ultra-App(Landroid/content/DialogInterface;I)V
    .registers 3

    .line 62
    iget-object p1, p0, Lcom/ibopro/ultra/App;->demo:Landroid/widget/Button;

    # invokes: Lcom/ibopro/ultra/apk;->onClick(Landroid/view/View;)V
    invoke-static {p0, p1}, Lcom/ibopro/ultra/App;->access$0(Lcom/ibopro/ultra/App;Landroid/view/View;)V

    return-void
.end method

.method synthetic lambda$3$com-ibopro-ultra-App(Landroid/content/DialogInterface;I)V
    .registers 4

    .line 76
    if-nez p2, :cond_7

    iget-object p1, p0, Lcom/ibopro/ultra/App;->lists:Landroid/view/View;

    invoke-virtual {p1}, Landroid/view/View;->performClick()Z

    .line 77
    :cond_7
    const/4 p1, 0x1

    if-ne p2, p1, :cond_1d

    iget-object v0, p0, Lcom/ibopro/ultra/App;->panel:Ljava/lang/String;

    invoke-virtual {p0, v0}, Lcom/ibopro/ultra/App;->note(Ljava/lang/String;)V

    iget-object v0, p0, Lcom/ibopro/ultra/App;->panel:Ljava/lang/String;

    invoke-static {p0, v0, p1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    iget-object p1, p0, Lcom/ibopro/ultra/App;->refresh:Landroid/view/View;

    # invokes: Lcom/ibopro/ultra/apk;->onClick(Landroid/view/View;)V
    invoke-static {p0, p1}, Lcom/ibopro/ultra/App;->access$0(Lcom/ibopro/ultra/App;Landroid/view/View;)V

    .line 78
    :cond_1d
    const/4 p1, 0x3

    if-ne p2, p1, :cond_23

    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->checkVideo()V

    .line 79
    :cond_23
    const/4 p1, 0x2

    if-ne p2, p1, :cond_4e

    iget-object p1, p0, Lcom/ibopro/ultra/App;->local:Ljava/lang/String;

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_4e

    new-instance p1, Landroid/app/AlertDialog$Builder;

    invoke-direct {p1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string p2, "\u00bfQuitar la lista de esta TV?"

    invoke-virtual {p1, p2}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-instance p2, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda4;

    invoke-direct {p2, p0}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda4;-><init>(Lcom/ibopro/ultra/App;)V

    const-string v0, "Quitar"

    invoke-virtual {p1, v0, p2}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string p2, "Cancelar"

    const/4 v0, 0x0

    invoke-virtual {p1, p2, v0}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 80
    :cond_4e
    return-void
.end method

.method synthetic lambda$4$com-ibopro-ultra-App(Landroid/content/DialogInterface;I)V
    .registers 3

    .line 79
    iget p1, p0, Lcom/ibopro/ultra/App;->generation:I

    add-int/lit8 p1, p1, 0x1

    iput p1, p0, Lcom/ibopro/ultra/App;->generation:I

    const-string p1, ""

    iput-object p1, p0, Lcom/ibopro/ultra/App;->local:Ljava/lang/String;

    iget-object p2, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    invoke-virtual {p2, p1}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V

    iget-object p1, p0, Lcom/ibopro/ultra/App;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {p1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    const-string p2, "url"

    invoke-interface {p1, p2}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    const-string p1, "Lista local eliminada"

    invoke-virtual {p0, p1}, Lcom/ibopro/ultra/App;->note(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$5$com-ibopro-ultra-App(Ljava/lang/String;IIZ)V
    .registers 21

    .line 93
    move-object/from16 v8, p0

    move-object/from16 v0, p1

    move/from16 v9, p2

    move/from16 v5, p3

    const-string v1, " "

    new-instance v4, Ljava/util/ArrayList;

    invoke-direct {v4}, Ljava/util/ArrayList;-><init>()V

    .line 95
    :try_start_f
    new-instance v3, Ljava/net/URL;

    invoke-direct {v3, v0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 96
    sget-object v6, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {v0, v6}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v6

    const-string v7, ".*\\.(mp4|mkv|webm)(\\?.*)?"

    invoke-virtual {v6, v7}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_2f

    new-instance v1, Lcom/ibopro/ultra/App$Item;

    const-string v3, "Video"

    invoke-direct {v1, v3, v0}, Lcom/ibopro/ultra/App$Item;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v4, v1}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const/4 v10, 0x0

    goto/16 :goto_1bc

    .line 98
    :cond_2f
    invoke-virtual {v3}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v3

    check-cast v3, Ljava/net/HttpURLConnection;
    :try_end_35
    .catch Ljava/lang/Exception; {:try_start_f .. :try_end_35} :catch_1ff
    .catchall {:try_start_f .. :try_end_35} :catchall_1fc

    const/16 v6, 0x2ee0

    :try_start_37
    invoke-virtual {v3, v6}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v6, 0x4e20

    invoke-virtual {v3, v6}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const-string v6, "User-Agent"

    const-string v7, "Imperium TVHD/64"

    invoke-virtual {v3, v6, v7}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 99
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v6

    div-int/lit8 v6, v6, 0x64

    const/4 v7, 0x2

    if-ne v6, v7, :cond_1f0

    .line 100
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getURL()Ljava/net/URL;

    move-result-object v6
    :try_end_53
    .catch Ljava/lang/Exception; {:try_start_37 .. :try_end_53} :catch_1f9
    .catchall {:try_start_37 .. :try_end_53} :catchall_1f6

    .line 101
    :try_start_53
    new-instance v10, Ljava/io/BufferedReader;

    new-instance v11, Ljava/io/InputStreamReader;

    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v12

    const-string v13, "UTF-8"

    invoke-direct {v11, v12, v13}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V

    invoke-direct {v10, v11}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_63
    .catchall {:try_start_53 .. :try_end_63} :catchall_1e4

    .line 102
    nop

    .line 103
    const-string v11, ""

    move-object v12, v11

    move-object v13, v12

    move-object v14, v13

    :goto_69
    :try_start_69
    invoke-virtual {v10}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v15

    if-eqz v15, :cond_1b8

    invoke-virtual {v4}, Ljava/util/ArrayList;->size()I

    move-result v2

    const v7, 0xc350

    if-lt v2, v7, :cond_7a

    goto/16 :goto_1b8

    .line 104
    :cond_7a
    iget v2, v8, Lcom/ibopro/ultra/App;->generation:I
    :try_end_7c
    .catchall {:try_start_69 .. :try_end_7c} :catchall_1dc

    if-eq v9, v2, :cond_87

    .line 119
    :try_start_7e
    invoke-virtual {v10}, Ljava/io/BufferedReader;->close()V
    :try_end_81
    .catchall {:try_start_7e .. :try_end_81} :catchall_1e4

    .line 128
    if-eqz v3, :cond_86

    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 104
    :cond_86
    return-void

    .line 105
    :cond_87
    :try_start_87
    const-string v2, "\ufeff"

    invoke-virtual {v15, v2, v11}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-eqz v7, :cond_98

    goto :goto_fc

    .line 106
    :cond_98
    const-string v7, "#EXT-X-"

    invoke-virtual {v2, v7}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_af

    invoke-virtual {v4}, Ljava/util/ArrayList;->clear()V

    new-instance v1, Lcom/ibopro/ultra/App$Item;

    const-string v2, "Transmisi\u00f3n HLS"

    invoke-direct {v1, v2, v0}, Lcom/ibopro/ultra/App$Item;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v4, v1}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    goto/16 :goto_1b8

    .line 107
    :cond_af
    const-string v7, "#EXTINF"

    invoke-virtual {v2, v7}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v7

    const/4 v15, 0x1

    if-eqz v7, :cond_ca

    const/16 v7, 0x2c

    invoke-virtual {v2, v7}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v7

    add-int/2addr v7, v15

    invoke-virtual {v2, v7}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v13

    move-object v12, v2

    const/4 v7, 0x2

    goto :goto_69

    .line 108
    :cond_ca
    const-string v7, "#EXTGRP:"

    invoke-virtual {v2, v7}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_d5

    move-object v14, v2

    const/4 v7, 0x2

    goto :goto_69

    .line 109
    :cond_d5
    const-string v7, "#"

    invoke-virtual {v2, v7}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_de

    goto :goto_fc

    .line 110
    :cond_de
    invoke-virtual {v12}, Ljava/lang/String;->isEmpty()Z

    move-result v7
    :try_end_e2
    .catchall {:try_start_87 .. :try_end_e2} :catchall_1dc

    const-string v15, "(?i)https?://.*"

    if-eqz v7, :cond_ed

    :try_start_e6
    invoke-virtual {v2, v15}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v7

    if-nez v7, :cond_ed

    goto :goto_fc

    .line 111
    :cond_ed
    new-instance v7, Ljava/net/URL;

    invoke-direct {v7, v6, v2}, Ljava/net/URL;-><init>(Ljava/net/URL;Ljava/lang/String;)V

    invoke-virtual {v7}, Ljava/net/URL;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v2, v15}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v7

    if-nez v7, :cond_ff

    .line 103
    :goto_fc
    const/4 v7, 0x2

    goto/16 :goto_69

    .line 112
    :cond_ff
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-static {v13}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v15

    invoke-direct {v7, v15}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v7, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    sget-object v12, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {v7, v12}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v7

    sget-object v12, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {v2, v12}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v12

    const-string v14, "[?]"

    invoke-virtual {v12, v14}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v12

    const/4 v14, 0x0

    aget-object v12, v12, v14

    .line 113
    const-string v15, "/series/"

    invoke-virtual {v12, v15}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v15

    if-nez v15, :cond_14b

    const-string v15, "series"

    invoke-virtual {v7, v15}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v15

    if-nez v15, :cond_14b

    const-string v15, ".*s[0-9]+e[0-9]+.*"

    invoke-virtual {v7, v15}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v15

    if-nez v15, :cond_14b

    const/4 v15, 0x0

    goto :goto_14c

    :cond_14b
    const/4 v15, 0x1

    .line 114
    :goto_14c
    const-string v14, "/movie/"

    invoke-virtual {v12, v14}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v14

    if-nez v14, :cond_176

    const-string v14, ".*[.](mp4|mkv|avi|webm)"

    invoke-virtual {v12, v14}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v12

    if-nez v12, :cond_176

    const-string v12, "pel\u00edcula"

    invoke-virtual {v7, v12}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v12

    if-nez v12, :cond_176

    const-string v12, "pelicula"

    invoke-virtual {v7, v12}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v12

    if-nez v12, :cond_176

    const-string v12, "movies"

    invoke-virtual {v7, v12}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v12

    if-nez v12, :cond_176

    const/4 v14, 0x0

    goto :goto_177

    :cond_176
    const/4 v14, 0x1

    .line 115
    :goto_177
    const-string v12, ".*(sport|deport|espn|f\u00fatbol|futbol|nba|nfl|liga|tennis|mlb).*"

    invoke-virtual {v7, v12}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v7

    .line 116
    if-eqz v5, :cond_18f

    if-eqz v15, :cond_183

    const/4 v12, 0x3

    goto :goto_188

    :cond_183
    if-eqz v14, :cond_187

    const/4 v12, 0x2

    goto :goto_188

    :cond_187
    const/4 v12, 0x1

    :goto_188
    if-eq v5, v12, :cond_18f

    const/4 v12, 0x4

    if-ne v5, v12, :cond_1b2

    if-eqz v7, :cond_1b2

    :cond_18f
    new-instance v7, Lcom/ibopro/ultra/App$Item;

    invoke-virtual {v13}, Ljava/lang/String;->isEmpty()Z

    move-result v12

    if-eqz v12, :cond_1ac

    new-instance v12, Ljava/lang/StringBuilder;

    const-string v13, "Canal "

    invoke-direct {v12, v13}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4}, Ljava/util/ArrayList;->size()I

    move-result v13

    const/4 v14, 0x1

    add-int/2addr v13, v14

    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v13

    :cond_1ac
    invoke-direct {v7, v13, v2}, Lcom/ibopro/ultra/App$Item;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v4, v7}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z
    :try_end_1b2
    .catchall {:try_start_e6 .. :try_end_1b2} :catchall_1dc

    .line 117
    :cond_1b2
    move-object v12, v11

    move-object v13, v12

    move-object v14, v13

    const/4 v7, 0x2

    goto/16 :goto_69

    .line 119
    :cond_1b8
    :goto_1b8
    :try_start_1b8
    invoke-virtual {v10}, Ljava/io/BufferedReader;->close()V
    :try_end_1bb
    .catchall {:try_start_1b8 .. :try_end_1bb} :catchall_1e4

    .line 121
    move-object v10, v3

    :goto_1bc
    :try_start_1bc
    new-instance v11, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;

    move-object v1, v11

    move-object/from16 v2, p0

    move/from16 v3, p2

    move/from16 v5, p3

    move/from16 v6, p4

    move-object/from16 v7, p1

    invoke-direct/range {v1 .. v7}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;-><init>(Lcom/ibopro/ultra/App;ILjava/util/ArrayList;IZLjava/lang/String;)V

    invoke-virtual {v8, v11}, Lcom/ibopro/ultra/App;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_1cf
    .catch Ljava/lang/Exception; {:try_start_1bc .. :try_end_1cf} :catch_1d9
    .catchall {:try_start_1bc .. :try_end_1cf} :catchall_1d6

    .line 127
    nop

    .line 128
    if-eqz v10, :cond_20e

    invoke-virtual {v10}, Ljava/net/HttpURLConnection;->disconnect()V

    goto :goto_20e

    :catchall_1d6
    move-exception v0

    move-object v2, v10

    goto :goto_210

    .line 127
    :catch_1d9
    move-exception v0

    move-object v2, v10

    goto :goto_201

    .line 119
    :catchall_1dc
    move-exception v0

    move-object v2, v0

    :try_start_1de
    invoke-virtual {v10}, Ljava/io/BufferedReader;->close()V

    throw v2
    :try_end_1e2
    .catchall {:try_start_1de .. :try_end_1e2} :catchall_1e2

    :catchall_1e2
    move-exception v0

    goto :goto_1e6

    :catchall_1e4
    move-exception v0

    const/4 v2, 0x0

    :goto_1e6
    if-eqz v2, :cond_1ee

    if-eq v2, v0, :cond_1ef

    :try_start_1ea
    invoke-virtual {v2, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    goto :goto_1ef

    :cond_1ee
    move-object v2, v0

    :cond_1ef
    :goto_1ef
    throw v2

    .line 99
    :cond_1f0
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0}, Ljava/io/IOException;-><init>()V

    throw v0
    :try_end_1f6
    .catch Ljava/lang/Exception; {:try_start_1ea .. :try_end_1f6} :catch_1f9
    .catchall {:try_start_1ea .. :try_end_1f6} :catchall_1f6

    .line 128
    :catchall_1f6
    move-exception v0

    move-object v2, v3

    goto :goto_210

    .line 127
    :catch_1f9
    move-exception v0

    move-object v2, v3

    goto :goto_201

    .line 128
    :catchall_1fc
    move-exception v0

    const/4 v2, 0x0

    goto :goto_210

    .line 127
    :catch_1ff
    move-exception v0

    const/4 v2, 0x0

    :goto_201
    :try_start_201
    new-instance v0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda3;

    invoke-direct {v0, v8, v9}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda3;-><init>(Lcom/ibopro/ultra/App;I)V

    invoke-virtual {v8, v0}, Lcom/ibopro/ultra/App;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_209
    .catchall {:try_start_201 .. :try_end_209} :catchall_20f

    .line 128
    if-eqz v2, :cond_20e

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 129
    :cond_20e
    :goto_20e
    return-void

    .line 128
    :catchall_20f
    move-exception v0

    :goto_210
    if-eqz v2, :cond_215

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_215
    throw v0
.end method

.method synthetic lambda$6$com-ibopro-ultra-App(ILjava/util/ArrayList;IZLjava/lang/String;)V
    .registers 7

    .line 122
    iget v0, p0, Lcom/ibopro/ultra/App;->generation:I

    if-ne p1, v0, :cond_79

    iget-boolean p1, p0, Lcom/ibopro/ultra/App;->closed:Z

    if-nez p1, :cond_79

    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->isFinishing()Z

    move-result p1

    if-eqz p1, :cond_f

    goto :goto_79

    .line 123
    :cond_f
    invoke-virtual {p2}, Ljava/util/ArrayList;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_32

    new-instance p1, Ljava/lang/StringBuilder;

    const-string p2, "Sin t\u00edtulos en "

    invoke-direct {p1, p2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object p2, Lcom/ibopro/ultra/App;->names:[Ljava/lang/String;

    aget-object p2, p2, p3

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, ". Revisa el contenido de la lista."

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lcom/ibopro/ultra/App;->note(Ljava/lang/String;)V

    return-void

    .line 124
    :cond_32
    if-eqz p4, :cond_50

    iget-object p1, p0, Lcom/ibopro/ultra/App;->summary:Landroid/widget/TextView;

    if-eqz p1, :cond_3f

    iget-object p1, p0, Lcom/ibopro/ultra/App;->summary:Landroid/widget/TextView;

    const-string v0, "Lista local activa"

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    :cond_3f
    iput-object p5, p0, Lcom/ibopro/ultra/App;->local:Ljava/lang/String;

    iget-object p1, p0, Lcom/ibopro/ultra/App;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {p1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    const-string v0, "url"

    invoke-interface {p1, v0, p5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 125
    :cond_50
    new-instance p1, Ljava/lang/StringBuilder;

    if-eqz p4, :cond_57

    const-string p4, "Lista guardada en esta TV \u00b7 "

    goto :goto_59

    :cond_57
    const-string p4, ""

    :goto_59
    invoke-static {p4}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p4

    invoke-direct {p1, p4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2}, Ljava/util/ArrayList;->size()I

    move-result p4

    invoke-virtual {p1, p4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p4, " t\u00edtulos \u00b7 OK para reproducir"

    invoke-virtual {p1, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lcom/ibopro/ultra/App;->note(Ljava/lang/String;)V

    invoke-virtual {p0, p2, p3}, Lcom/ibopro/ultra/App;->showList(Ljava/util/ArrayList;I)V

    .line 126
    return-void

    .line 122
    :cond_79
    :goto_79
    return-void
.end method

.method synthetic lambda$7$com-ibopro-ultra-App(I)V
    .registers 3

    .line 127
    iget v0, p0, Lcom/ibopro/ultra/App;->generation:I

    if-ne p1, v0, :cond_d

    iget-boolean p1, p0, Lcom/ibopro/ultra/App;->closed:Z

    if-nez p1, :cond_d

    const-string p1, "No se pudo leer la lista. Comprueba la direcci\u00f3n y la conexi\u00f3n."

    invoke-virtual {p0, p1}, Lcom/ibopro/ultra/App;->note(Ljava/lang/String;)V

    :cond_d
    return-void
.end method

.method synthetic lambda$8$com-ibopro-ultra-App(Ljava/util/ArrayList;Landroid/widget/ListView;Landroid/widget/AdapterView;Landroid/view/View;IJ)V
    .registers 8

    .line 133
    invoke-virtual {p0, p1, p2, p5}, Lcom/ibopro/ultra/App;->play(Ljava/util/ArrayList;Landroid/widget/ListView;I)V

    return-void
.end method

.method synthetic lambda$9$com-ibopro-ultra-App(Ljava/util/ArrayList;[ILandroid/widget/ListView;Landroid/widget/VideoView;)V
    .registers 7

    .line 138
    const/4 v0, 0x0

    aget v1, p2, v0

    invoke-virtual {p1, v1}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lcom/ibopro/ultra/App$Item;

    aget p2, p2, v0

    invoke-virtual {p3, p2}, Landroid/widget/ListView;->setSelection(I)V

    invoke-virtual {p4}, Landroid/widget/VideoView;->stopPlayback()V

    iget-object p2, p1, Lcom/ibopro/ultra/App$Item;->url:Ljava/lang/String;

    invoke-static {p2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p2

    invoke-virtual {p4, p2}, Landroid/widget/VideoView;->setVideoURI(Landroid/net/Uri;)V

    invoke-virtual {p4}, Landroid/widget/VideoView;->start()V

    iget-object p1, p1, Lcom/ibopro/ultra/App$Item;->name:Ljava/lang/String;

    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    return-void
.end method

.method loadList(Ljava/lang/String;IZ)V
    .registers 12

    .line 91
    iget v0, p0, Lcom/ibopro/ultra/App;->generation:I

    add-int/lit8 v4, v0, 0x1

    iput v4, p0, Lcom/ibopro/ultra/App;->generation:I

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "Cargando "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v1, Lcom/ibopro/ultra/App;->names:[Ljava/lang/String;

    aget-object v1, v1, p2

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "\u2026"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lcom/ibopro/ultra/App;->note(Ljava/lang/String;)V

    .line 92
    new-instance v0, Ljava/lang/Thread;

    new-instance v7, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;

    move-object v1, v7

    move-object v2, p0

    move-object v3, p1

    move v5, p2

    move v6, p3

    invoke-direct/range {v1 .. v6}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;-><init>(Lcom/ibopro/ultra/App;Ljava/lang/String;IIZ)V

    invoke-direct {v0, v7}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 129
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 130
    return-void
.end method

.method note(Ljava/lang/String;)V
    .registers 3

    .line 39
    iput-object p1, p0, Lcom/ibopro/ultra/App;->feedback:Ljava/lang/String;

    iget-object v0, p0, Lcom/ibopro/ultra/App;->info:Landroid/widget/TextView;

    if-eqz v0, :cond_b

    iget-object v0, p0, Lcom/ibopro/ultra/App;->info:Landroid/widget/TextView;

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    :cond_b
    iget-object v0, p0, Lcom/ibopro/ultra/App;->status:Landroid/widget/TextView;

    if-eqz v0, :cond_14

    iget-object v0, p0, Lcom/ibopro/ultra/App;->status:Landroid/widget/TextView;

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    :cond_14
    return-void
.end method

.method public onClick(Landroid/view/View;)V
    .registers 5

    .line 61
    iget-object v0, p0, Lcom/ibopro/ultra/App;->demo:Landroid/widget/Button;

    if-ne p1, v0, :cond_33

    iget-boolean v0, p0, Lcom/ibopro/ultra/App;->offline:Z

    if-eqz v0, :cond_33

    .line 62
    new-instance p1, Landroid/app/AlertDialog$Builder;

    invoke-direct {p1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v0, "Panel sin conexi\u00f3n"

    invoke-virtual {p1, v0}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string v0, "Puedes probar el reproductor con un video local de 30 segundos. La demo del servicio requiere conexi\u00f3n."

    invoke-virtual {p1, v0}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-instance v0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda0;

    invoke-direct {v0, p0}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda0;-><init>(Lcom/ibopro/ultra/App;)V

    const-string v1, "Probar video"

    invoke-virtual {p1, v1, v0}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-instance v0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda1;

    invoke-direct {v0, p0}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda1;-><init>(Lcom/ibopro/ultra/App;)V

    const-string v1, "Reintentar"

    invoke-virtual {p1, v1, v0}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    return-void

    .line 64
    :cond_33
    iget-object v0, p0, Lcom/ibopro/ultra/App;->manual:Landroid/widget/Button;

    if-ne p1, v0, :cond_43

    iget-object v0, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    invoke-virtual {v0}, Landroid/widget/EditText;->getVisibility()I

    move-result v0

    if-nez v0, :cond_43

    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->readLink()V

    return-void

    .line 65
    :cond_43
    iget-object v0, p0, Lcom/ibopro/ultra/App;->manual:Landroid/widget/Button;

    if-ne p1, v0, :cond_5d

    invoke-super {p0, p1}, Lcom/ibopro/ultra/apk;->onClick(Landroid/view/View;)V

    iget-object p1, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    iget-object v0, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    invoke-virtual {v0}, Landroid/widget/EditText;->length()I

    move-result v0

    invoke-virtual {p1, v0}, Landroid/widget/EditText;->setSelection(I)V

    iget-object p1, p0, Lcom/ibopro/ultra/App;->manual:Landroid/widget/Button;

    const-string v0, "Abrir y guardar en esta TV"

    invoke-virtual {p1, v0}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    return-void

    .line 66
    :cond_5d
    iget-object v0, p0, Lcom/ibopro/ultra/App;->settings:Landroid/view/View;

    if-ne p1, v0, :cond_6b

    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->compat()Z

    move-result v0

    if-eqz v0, :cond_6b

    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->options()V

    return-void

    .line 70
    :cond_6b
    iget-object v0, p0, Lcom/ibopro/ultra/App;->exit:Landroid/view/View;

    if-ne p1, v0, :cond_73

    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->finish()V

    return-void

    .line 71
    :cond_73
    invoke-super {p0, p1}, Lcom/ibopro/ultra/apk;->onClick(Landroid/view/View;)V

    .line 72
    return-void
.end method

.method public onCreate(Landroid/os/Bundle;)V
    .registers 5

    .line 8
    const-string v0, "tv63"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/ibopro/ultra/App;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    iput-object v0, p0, Lcom/ibopro/ultra/App;->prefs:Landroid/content/SharedPreferences;

    iget-object v0, p0, Lcom/ibopro/ultra/App;->prefs:Landroid/content/SharedPreferences;

    const-string v1, "url"

    const-string v2, ""

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/ibopro/ultra/App;->local:Ljava/lang/String;

    .line 9
    invoke-super {p0, p1}, Lcom/ibopro/ultra/apk;->onCreate(Landroid/os/Bundle;)V

    invoke-static {p0}, Lcom/ibopro/ultra/Intro;->show(Landroid/app/Activity;)V

    .line 10
    iget-object p1, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    if-nez p1, :cond_20

    return-void

    .line 11
    :cond_20
    iget-object p1, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    iget-object v0, p0, Lcom/ibopro/ultra/App;->local:Ljava/lang/String;

    invoke-virtual {p1, v0}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V

    iget-object p1, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Landroid/widget/EditText;->setSingleLine(Z)V

    iget-object p1, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    const/4 v0, 0x6

    invoke-virtual {p1, v0}, Landroid/widget/EditText;->setImeOptions(I)V

    iget-object p1, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    const v0, 0x80011

    invoke-virtual {p1, v0}, Landroid/widget/EditText;->setInputType(I)V

    .line 12
    iget-object p1, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    new-instance v0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda12;

    invoke-direct {v0, p0}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda12;-><init>(Lcom/ibopro/ultra/App;)V

    invoke-virtual {p1, v0}, Landroid/widget/EditText;->setOnEditorActionListener(Landroid/widget/TextView$OnEditorActionListener;)V

    .line 13
    iget-object p1, p0, Lcom/ibopro/ultra/App;->local:Ljava/lang/String;

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_52

    const-string p1, "Lista local disponible \u00b7 Elige una secci\u00f3n"

    invoke-virtual {p0, p1}, Lcom/ibopro/ultra/App;->note(Ljava/lang/String;)V

    .line 14
    :cond_52
    return-void
.end method

.method public onDestroy()V
    .registers 3

    .line 38
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/ibopro/ultra/App;->closed:Z

    iget v1, p0, Lcom/ibopro/ultra/App;->generation:I

    add-int/2addr v1, v0

    iput v1, p0, Lcom/ibopro/ultra/App;->generation:I

    invoke-static {p0}, Lcom/ibopro/ultra/Intro;->close(Landroid/app/Activity;)V

    invoke-super {p0}, Lcom/ibopro/ultra/apk;->onDestroy()V

    return-void
.end method

.method public onErrorResponse(Lcom/android/volley/VolleyError;)V
    .registers 3

    .line 41
    const-string v0, "Panel sin respuesta. Revisa la conexi\u00f3n o abre una lista M3U."

    iput-object v0, p0, Lcom/ibopro/ultra/App;->panel:Ljava/lang/String;

    .line 42
    nop

    :goto_5
    if-nez p1, :cond_3c

    .line 46
    const/4 p1, 0x1

    iput-boolean p1, p0, Lcom/ibopro/ultra/App;->offline:Z

    .line 47
    iget-object p1, p0, Lcom/ibopro/ultra/App;->summary:Landroid/widget/TextView;

    if-eqz p1, :cond_20

    iget-object p1, p0, Lcom/ibopro/ultra/App;->summary:Landroid/widget/TextView;

    iget-object v0, p0, Lcom/ibopro/ultra/App;->local:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_1b

    const-string v0, "Panel sin conexi\u00f3n \u00b7 Abre Listas"

    goto :goto_1d

    :cond_1b
    const-string v0, "Lista local activa"

    :goto_1d
    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 48
    :cond_20
    iget-object p1, p0, Lcom/ibopro/ultra/App;->address:Landroid/widget/TextView;

    if-eqz p1, :cond_2b

    iget-object p1, p0, Lcom/ibopro/ultra/App;->address:Landroid/widget/TextView;

    const-string v0, "Panel sin conexi\u00f3n"

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 49
    :cond_2b
    iget-object p1, p0, Lcom/ibopro/ultra/App;->local:Ljava/lang/String;

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_36

    iget-object p1, p0, Lcom/ibopro/ultra/App;->panel:Ljava/lang/String;

    goto :goto_38

    :cond_36
    const-string p1, "Lista local activa \u00b7 Panel sin conexi\u00f3n"

    :goto_38
    invoke-virtual {p0, p1}, Lcom/ibopro/ultra/App;->note(Ljava/lang/String;)V

    .line 50
    return-void

    .line 43
    :cond_3c
    instance-of v0, p1, Ljava/net/UnknownHostException;

    if-eqz v0, :cond_44

    const-string v0, "No se encuentra el servidor del panel. Revisa Internet y DNS."

    iput-object v0, p0, Lcom/ibopro/ultra/App;->panel:Ljava/lang/String;

    .line 44
    :cond_44
    instance-of v0, p1, Ljavax/net/ssl/SSLException;

    if-eqz v0, :cond_4c

    const-string v0, "No se pudo verificar la conexi\u00f3n segura del panel."

    iput-object v0, p0, Lcom/ibopro/ultra/App;->panel:Ljava/lang/String;

    .line 42
    :cond_4c
    invoke-virtual {p1}, Ljava/lang/Throwable;->getCause()Ljava/lang/Throwable;

    move-result-object p1

    goto :goto_5
.end method

.method public onResponse(Ljava/lang/Object;)V
    .registers 7

    .line 52
    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/ibopro/ultra/App;->offline:Z

    const-string v1, "Panel conectado"

    iput-object v1, p0, Lcom/ibopro/ultra/App;->panel:Ljava/lang/String;

    .line 53
    instance-of v1, p1, Lorg/json/JSONObject;

    if-eqz v1, :cond_4d

    .line 54
    move-object v1, p1

    check-cast v1, Lorg/json/JSONObject;

    .line 55
    const-string v2, "error"

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_1c

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    iput-object v2, p0, Lcom/ibopro/ultra/App;->panel:Ljava/lang/String;

    .line 56
    :cond_1c
    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->compat()Z

    move-result v2

    if-eqz v2, :cond_4d

    const-string v2, "playlist"

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_4d

    iget v3, p0, Lcom/ibopro/ultra/App;->cat:I

    if-nez v3, :cond_39

    const-string v3, "demoExpires"

    invoke-virtual {v1, v3}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_4d

    const/4 v3, 0x1

    iput v3, p0, Lcom/ibopro/ultra/App;->cat:I

    :cond_39
    iget v3, p0, Lcom/ibopro/ultra/App;->cat:I

    const/4 v4, 0x1

    if-lt v3, v4, :cond_4d

    iget v3, p0, Lcom/ibopro/ultra/App;->cat:I

    const/4 v4, 0x4

    if-gt v3, v4, :cond_4d

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iget v1, p0, Lcom/ibopro/ultra/App;->cat:I

    invoke-virtual {p0, p1, v1, v0}, Lcom/ibopro/ultra/App;->loadList(Ljava/lang/String;IZ)V

    return-void

    .line 58
    :cond_4d
    invoke-super {p0, p1}, Lcom/ibopro/ultra/apk;->onResponse(Ljava/lang/Object;)V

    .line 59
    return-void
.end method

.method options()V
    .registers 6

    .line 74
    const-string v0, "Probar video sin conexi\u00f3n"

    const-string v1, "Volver"

    const-string v2, "Administrar listas"

    const-string v3, "Consultar panel"

    const-string v4, "Olvidar lista local"

    filled-new-array {v2, v3, v4, v0, v1}, [Ljava/lang/String;

    move-result-object v0

    .line 75
    new-instance v1, Landroid/app/AlertDialog$Builder;

    invoke-direct {v1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v2, "Imperium TVHD 71 \u00b7 Ajustes"

    invoke-virtual {v1, v2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    new-instance v2, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda10;

    invoke-direct {v2, p0}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda10;-><init>(Lcom/ibopro/ultra/App;)V

    invoke-virtual {v1, v0, v2}, Landroid/app/AlertDialog$Builder;->setItems([Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 80
    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 81
    return-void
.end method

.method play(Ljava/util/ArrayList;Landroid/widget/ListView;I)V
    .registers 15
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/ArrayList<",
            "Lcom/ibopro/ultra/App$Item;",
            ">;",
            "Landroid/widget/ListView;",
            "I)V"
        }
    .end annotation

    .line 136
    new-instance v6, Landroid/app/Dialog;

    const v0, 0x103000a

    invoke-direct {v6, p0, v0}, Landroid/app/Dialog;-><init>(Landroid/content/Context;I)V

    .line 137
    new-instance v7, Landroid/widget/VideoView;

    invoke-direct {v7, p0}, Landroid/widget/VideoView;-><init>(Landroid/content/Context;)V

    invoke-virtual {v6, v7}, Landroid/app/Dialog;->setContentView(Landroid/view/View;)V

    filled-new-array {p3}, [I

    move-result-object v8

    .line 138
    new-instance v9, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;

    move-object v0, v9

    move-object v1, p0

    move-object v2, p1

    move-object v3, v8

    move-object v4, p2

    move-object v5, v7

    invoke-direct/range {v0 .. v5}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;-><init>(Lcom/ibopro/ultra/App;Ljava/util/ArrayList;[ILandroid/widget/ListView;Landroid/widget/VideoView;)V

    .line 139
    new-instance v0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda6;

    invoke-direct {v0, p0, v6}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda6;-><init>(Lcom/ibopro/ultra/App;Landroid/app/Dialog;)V

    invoke-virtual {v7, v0}, Landroid/widget/VideoView;->setOnErrorListener(Landroid/media/MediaPlayer$OnErrorListener;)V

    .line 140
    new-instance v0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda7;

    invoke-direct {v0, v6}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda7;-><init>(Landroid/app/Dialog;)V

    invoke-virtual {v7, v0}, Landroid/widget/VideoView;->setOnCompletionListener(Landroid/media/MediaPlayer$OnCompletionListener;)V

    .line 141
    new-instance v0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda8;

    invoke-direct {v0, v7, p2, v8}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda8;-><init>(Landroid/widget/VideoView;Landroid/widget/ListView;[I)V

    invoke-virtual {v6, v0}, Landroid/app/Dialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    .line 142
    new-instance v10, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;

    move-object v0, v10

    move-object v1, v6

    move-object v2, v7

    move-object v4, p1

    move-object v5, v9

    invoke-direct/range {v0 .. v5}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;-><init>(Landroid/app/Dialog;Landroid/widget/VideoView;[ILjava/util/ArrayList;Ljava/lang/Runnable;)V

    invoke-virtual {v6, v10}, Landroid/app/Dialog;->setOnKeyListener(Landroid/content/DialogInterface$OnKeyListener;)V

    .line 151
    invoke-virtual {v6}, Landroid/app/Dialog;->show()V

    invoke-virtual {v7}, Landroid/widget/VideoView;->requestFocus()Z

    invoke-interface {v9}, Ljava/lang/Runnable;->run()V

    .line 152
    return-void
.end method

.method readLink()V
    .registers 5

    .line 83
    iget-object v0, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    invoke-virtual {v0}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    .line 84
    const-string v1, "(?i)https?://[^\\s]+"

    invoke-virtual {v0, v1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_21

    const-string v0, "Escribe una direcci\u00f3n completa con http o https."

    invoke-virtual {p0, v0}, Lcom/ibopro/ultra/App;->note(Ljava/lang/String;)V

    iget-object v0, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    invoke-virtual {v0}, Landroid/widget/EditText;->requestFocus()Z

    return-void

    .line 85
    :cond_21
    const-string v1, "input_method"

    invoke-virtual {p0, v1}, Lcom/ibopro/ultra/App;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/view/inputmethod/InputMethodManager;

    iget-object v2, p0, Lcom/ibopro/ultra/App;->link:Landroid/widget/EditText;

    invoke-virtual {v2}, Landroid/widget/EditText;->getWindowToken()Landroid/os/IBinder;

    move-result-object v2

    const/4 v3, 0x0

    invoke-virtual {v1, v2, v3}, Landroid/view/inputmethod/InputMethodManager;->hideSoftInputFromWindow(Landroid/os/IBinder;I)Z

    .line 86
    const/4 v1, 0x1

    invoke-virtual {p0, v0, v3, v1}, Lcom/ibopro/ultra/App;->loadList(Ljava/lang/String;IZ)V

    .line 87
    return-void
.end method

.method public showDashboard()V
    .registers 2

    .line 37
    invoke-virtual {p0}, Lcom/ibopro/ultra/App;->compat()Z

    move-result v0

    if-nez v0, :cond_9

    invoke-super {p0}, Lcom/ibopro/ultra/apk;->showDashboard()V

    :cond_9
    return-void
.end method

.method showList(Ljava/util/ArrayList;I)V
    .registers 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/ArrayList<",
            "Lcom/ibopro/ultra/App$Item;",
            ">;I)V"
        }
    .end annotation

    .line 132
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    new-instance v1, Ljava/lang/StringBuilder;

    sget-object v2, Lcom/ibopro/ultra/App;->names:[Ljava/lang/String;

    aget-object p2, v2, p2

    invoke-static {p2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p2

    invoke-direct {v1, p2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string p2, "  \u00b7  "

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p1}, Ljava/util/ArrayList;->size()I

    move-result v1

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p2

    new-instance v0, Landroid/widget/ArrayAdapter;

    const v1, 0x1090003

    invoke-direct {v0, p0, v1, p1}, Landroid/widget/ArrayAdapter;-><init>(Landroid/content/Context;ILjava/util/List;)V

    const/4 v1, 0x0

    invoke-virtual {p2, v0, v1}, Landroid/app/AlertDialog$Builder;->setAdapter(Landroid/widget/ListAdapter;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p2

    invoke-virtual {p2}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object p2

    .line 133
    invoke-virtual {p2}, Landroid/app/AlertDialog;->show()V

    invoke-virtual {p2}, Landroid/app/AlertDialog;->getListView()Landroid/widget/ListView;

    move-result-object p2

    new-instance v0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda11;

    invoke-direct {v0, p0, p1, p2}, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda11;-><init>(Lcom/ibopro/ultra/App;Ljava/util/ArrayList;Landroid/widget/ListView;)V

    invoke-virtual {p2, v0}, Landroid/widget/ListView;->setOnItemClickListener(Landroid/widget/AdapterView$OnItemClickListener;)V

    const/4 p1, 0x0

    invoke-virtual {p2, p1}, Landroid/widget/ListView;->setSelection(I)V

    invoke-virtual {p2}, Landroid/widget/ListView;->requestFocus()Z

    .line 134
    return-void
.end method

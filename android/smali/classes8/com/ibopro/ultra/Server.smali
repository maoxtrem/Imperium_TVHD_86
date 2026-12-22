.class public final Lcom/ibopro/ultra/Server;
.super Ljava/lang/Object;
.source "Server.java"


# direct methods
.method public constructor <init>()V
    .registers 1

    .line 10
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static add(Landroid/app/Activity;Landroid/view/ViewGroup;)V
    .registers 4

    .line 43
    const-string v0, "Cambiar servidor"

    invoke-static {p0, v0}, Lcom/ibopro/ultra/Server;->button(Landroid/app/Activity;Ljava/lang/String;)Landroid/widget/Button;

    move-result-object v0

    .line 44
    new-instance v1, Lcom/ibopro/ultra/Server$2;

    invoke-direct {v1, p0}, Lcom/ibopro/ultra/Server$2;-><init>(Landroid/app/Activity;)V

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 45
    invoke-virtual {p1, v0}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    .line 46
    return-void
.end method

.method public static api(Landroid/content/Context;)Ljava/lang/String;
    .registers 2

    .line 13
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-static {p0}, Lcom/ibopro/ultra/Server;->root(Landroid/content/Context;)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string p0, "/api/services"

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static button(Landroid/app/Activity;Ljava/lang/String;)Landroid/widget/Button;
    .registers 3

    .line 40
    new-instance v0, Landroid/widget/Button;

    invoke-direct {v0, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    const/16 p0, -0x1b5b

    invoke-virtual {v0, p0}, Landroid/widget/Button;->setTextColor(I)V

    const/high16 p0, 0x41800000    # 16.0f

    invoke-virtual {v0, p0}, Landroid/widget/Button;->setTextSize(F)V

    const/4 p0, 0x0

    invoke-virtual {v0, p0}, Landroid/widget/Button;->setAllCaps(Z)V

    invoke-static {v0}, Lcom/ibopro/ultra/Server;->style(Landroid/view/View;)V

    return-object v0
.end method

.method static dp(Landroid/content/Context;I)I
    .registers 4

    .line 26
    int-to-float p1, p1

    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object p0

    invoke-virtual {p0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object p0

    iget p0, p0, Landroid/util/DisplayMetrics;->density:F

    mul-float p1, p1, p0

    float-to-double p0, p1

    const-wide/high16 v0, 0x3fe0000000000000L    # 0.5

    add-double/2addr p0, v0

    double-to-int p0, p0

    return p0
.end method

.method public static gate(Landroid/app/Activity;)Z
    .registers 2

    .line 48
    invoke-static {p0}, Lcom/ibopro/ultra/Server;->root(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_c

    const/4 p0, 0x0

    return p0

    .line 49
    :cond_c
    invoke-static {p0}, Lcom/ibopro/ultra/Server;->show(Landroid/app/Activity;)V

    const/4 p0, 0x1

    return p0
.end method

.method public static mobile(Landroid/content/Context;)Ljava/lang/String;
    .registers 2

    .line 14
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-static {p0}, Lcom/ibopro/ultra/Server;->root(Landroid/content/Context;)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string p0, "/movil"

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static normalize(Ljava/lang/String;)Ljava/lang/String;
    .registers 9

    .line 17
    const-string v0, "."

    const-string v1, ":"

    const-string v2, ""

    :try_start_6
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 18
    const-string v3, "://"

    invoke-virtual {p0, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v3
    :try_end_10
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_10} :catch_a9

    const-string v4, "https://"

    if-nez v3, :cond_21

    :try_start_14
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 19
    :cond_21
    new-instance v3, Ljava/net/URI;

    invoke-direct {v3, p0}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    .line 20
    invoke-virtual {v3}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v3}, Ljava/net/URI;->getPort()I

    move-result v5

    .line 21
    const-string v6, "https"

    invoke-virtual {v3}, Ljava/net/URI;->getScheme()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_a8

    if-eqz p0, :cond_a8

    invoke-virtual {v3}, Ljava/net/URI;->getUserInfo()Ljava/lang/String;

    move-result-object v6

    if-nez v6, :cond_a8

    invoke-virtual {v3}, Ljava/net/URI;->getRawQuery()Ljava/lang/String;

    move-result-object v6

    if-nez v6, :cond_a8

    invoke-virtual {v3}, Ljava/net/URI;->getRawFragment()Ljava/lang/String;

    move-result-object v6

    if-nez v6, :cond_a8

    if-eqz v5, :cond_a8

    const v6, 0xffff

    if-gt v5, v6, :cond_a8

    invoke-virtual {v3}, Ljava/net/URI;->getRawAuthority()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v6, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_60

    goto :goto_a8

    .line 22
    :cond_60
    invoke-virtual {v3}, Ljava/net/URI;->getRawPath()Ljava/lang/String;

    move-result-object v3

    const-string v6, "/*"

    invoke-virtual {v3, v6}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_a7

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v3

    if-nez v3, :cond_a7

    invoke-virtual {p0, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-nez v0, :cond_79

    goto :goto_a7

    .line 23
    :cond_79
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v3}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    if-ltz v5, :cond_9d

    const/16 v0, 0x1bb

    if-ne v5, v0, :cond_8f

    goto :goto_9d

    :cond_8f
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    goto :goto_9e

    :cond_9d
    :goto_9d
    move-object v0, v2

    :goto_9e
    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_a6
    .catch Ljava/lang/Exception; {:try_start_14 .. :try_end_a6} :catch_a9

    return-object p0

    .line 22
    :cond_a7
    :goto_a7
    return-object v2

    .line 21
    :cond_a8
    :goto_a8
    return-object v2

    .line 24
    :catch_a9
    move-exception p0

    return-object v2
.end method

.method static prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    .registers 3

    .line 11
    const-string v0, "imperium_server"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    return-object p0
.end method

.method public static root(Landroid/content/Context;)Ljava/lang/String;
    .registers 3

    .line 12
    invoke-static {p0}, Lcom/ibopro/ultra/Server;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object p0

    const-string v0, "origin"

    const-string v1, ""

    invoke-interface {p0, v0, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method public static show(Landroid/app/Activity;)V
    .registers 15

    .line 52
    invoke-static {p0}, Lcom/ibopro/ultra/Server;->root(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v0

    .line 53
    new-instance v1, Landroid/app/Dialog;

    const v2, 0x103000a

    invoke-direct {v1, p0, v2}, Landroid/app/Dialog;-><init>(Landroid/content/Context;I)V

    .line 54
    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Landroid/app/Dialog;->setCanceledOnTouchOutside(Z)V

    .line 55
    new-instance v3, Lcom/ibopro/ultra/Server$3;

    invoke-direct {v3, v0, p0}, Lcom/ibopro/ultra/Server$3;-><init>(Ljava/lang/String;Landroid/app/Activity;)V

    invoke-virtual {v1, v3}, Landroid/app/Dialog;->setOnCancelListener(Landroid/content/DialogInterface$OnCancelListener;)V

    .line 56
    new-instance v3, Landroid/widget/ScrollView;

    invoke-direct {v3, p0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    const/4 v4, 0x1

    invoke-virtual {v3, v4}, Landroid/widget/ScrollView;->setFillViewport(Z)V

    const v5, -0xeff0ef

    invoke-virtual {v3, v5}, Landroid/widget/ScrollView;->setBackgroundColor(I)V

    .line 57
    new-instance v5, Landroid/widget/LinearLayout;

    invoke-direct {v5, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    invoke-virtual {v5, v4}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const/16 v6, 0x11

    invoke-virtual {v5, v6}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 58
    const/16 v7, 0x10

    invoke-static {p0, v7}, Lcom/ibopro/ultra/Server;->dp(Landroid/content/Context;I)I

    move-result v7

    invoke-virtual {v5, v7, v7, v7, v7}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    invoke-virtual {v3, v5}, Landroid/widget/ScrollView;->addView(Landroid/view/View;)V

    .line 59
    const/16 v8, 0x21c

    invoke-static {p0, v8}, Lcom/ibopro/ultra/Server;->dp(Landroid/content/Context;I)I

    move-result v8

    invoke-virtual {p0}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object v9

    invoke-virtual {v9}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v9

    iget v9, v9, Landroid/util/DisplayMetrics;->widthPixels:I

    mul-int/lit8 v10, v7, 0x2

    sub-int/2addr v9, v10

    invoke-static {v8, v9}, Ljava/lang/Math;->min(II)I

    move-result v8

    .line 60
    new-instance v9, Landroid/widget/TextView;

    invoke-direct {v9, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v10, "IMPERIUM TVHD"

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const/high16 v10, 0x41c80000    # 25.0f

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setTextSize(F)V

    const v10, -0x103e94

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setTextColor(I)V

    invoke-virtual {v9, v6}, Landroid/widget/TextView;->setGravity(I)V

    const/4 v10, -0x2

    invoke-virtual {v5, v9, v8, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;II)V

    .line 61
    new-instance v9, Landroid/widget/TextView;

    invoke-direct {v9, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v11, "URL del servidor del panel"

    invoke-virtual {v9, v11}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const/high16 v11, 0x41880000    # 17.0f

    invoke-virtual {v9, v11}, Landroid/widget/TextView;->setTextSize(F)V

    div-int/lit8 v12, v7, 0x2

    invoke-virtual {v9, v2, v7, v2, v12}, Landroid/widget/TextView;->setPadding(IIII)V

    const/4 v13, -0x1

    invoke-virtual {v9, v13}, Landroid/widget/TextView;->setTextColor(I)V

    invoke-virtual {v5, v9, v8, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;II)V

    .line 62
    new-instance v9, Landroid/widget/EditText;

    invoke-direct {v9, p0}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    invoke-virtual {v9, v4}, Landroid/widget/EditText;->setSingleLine(Z)V

    invoke-virtual {v9, v6}, Landroid/widget/EditText;->setInputType(I)V

    const/4 v4, 0x6

    invoke-virtual {v9, v4}, Landroid/widget/EditText;->setImeOptions(I)V

    invoke-virtual {v9, v11}, Landroid/widget/EditText;->setTextSize(F)V

    invoke-virtual {v9, v13}, Landroid/widget/EditText;->setTextColor(I)V

    const v4, -0x363944

    invoke-virtual {v9, v4}, Landroid/widget/EditText;->setHintTextColor(I)V

    const-string v4, "https://panel.tudominio.com"

    invoke-virtual {v9, v4}, Landroid/widget/EditText;->setHint(Ljava/lang/CharSequence;)V

    invoke-virtual {v9, v0}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v4

    invoke-virtual {v9, v4}, Landroid/widget/EditText;->setSelection(I)V

    invoke-static {v9}, Lcom/ibopro/ultra/Server;->style(Landroid/view/View;)V

    invoke-virtual {v5, v9, v8, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;II)V

    .line 63
    new-instance v4, Landroid/widget/TextView;

    invoke-direct {v4, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v6, "Usa el dominio HTTPS del panel, sin rutas ni contrase\u00f1as."

    invoke-virtual {v4, v6}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v6, -0x1f2941

    invoke-virtual {v4, v6}, Landroid/widget/TextView;->setTextColor(I)V

    const/high16 v6, 0x41600000    # 14.0f

    invoke-virtual {v4, v6}, Landroid/widget/TextView;->setTextSize(F)V

    invoke-virtual {v4, v2, v12, v2, v7}, Landroid/widget/TextView;->setPadding(IIII)V

    invoke-virtual {v5, v4, v8, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;II)V

    .line 64
    const-string v2, "Guardar y continuar"

    invoke-static {p0, v2}, Lcom/ibopro/ultra/Server;->button(Landroid/app/Activity;Ljava/lang/String;)Landroid/widget/Button;

    move-result-object v2

    invoke-virtual {v5, v2, v8, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;II)V

    .line 65
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-nez v0, :cond_eb

    const-string v0, "Salir"

    goto :goto_ed

    :cond_eb
    const-string v0, "Cancelar"

    :goto_ed
    invoke-static {p0, v0}, Lcom/ibopro/ultra/Server;->button(Landroid/app/Activity;Ljava/lang/String;)Landroid/widget/Button;

    move-result-object v0

    invoke-virtual {v5, v0, v8, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;II)V

    .line 66
    new-instance v5, Lcom/ibopro/ultra/Server$4;

    invoke-direct {v5, v1}, Lcom/ibopro/ultra/Server$4;-><init>(Landroid/app/Dialog;)V

    invoke-virtual {v0, v5}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 67
    new-instance v0, Lcom/ibopro/ultra/Server$5;

    invoke-direct {v0, v9, v4, p0, v1}, Lcom/ibopro/ultra/Server$5;-><init>(Landroid/widget/EditText;Landroid/widget/TextView;Landroid/app/Activity;Landroid/app/Dialog;)V

    invoke-virtual {v2, v0}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 73
    new-instance v0, Lcom/ibopro/ultra/Server$6;

    invoke-direct {v0, p0, v9, v2}, Lcom/ibopro/ultra/Server$6;-><init>(Landroid/app/Activity;Landroid/widget/EditText;Landroid/widget/Button;)V

    invoke-virtual {v9, v0}, Landroid/widget/EditText;->setOnEditorActionListener(Landroid/widget/TextView$OnEditorActionListener;)V

    .line 76
    new-instance v0, Lcom/ibopro/ultra/Server$7;

    invoke-direct {v0, v2, p0, v9}, Lcom/ibopro/ultra/Server$7;-><init>(Landroid/widget/Button;Landroid/app/Activity;Landroid/widget/EditText;)V

    invoke-virtual {v9, v0}, Landroid/widget/EditText;->setOnKeyListener(Landroid/view/View$OnKeyListener;)V

    .line 80
    invoke-virtual {v1, v3}, Landroid/app/Dialog;->setContentView(Landroid/view/View;)V

    invoke-virtual {v1}, Landroid/app/Dialog;->show()V

    invoke-virtual {v9}, Landroid/widget/EditText;->requestFocus()Z

    .line 81
    return-void
.end method

.method static style(Landroid/view/View;)V
    .registers 3

    .line 28
    new-instance v0, Lcom/ibopro/ultra/Server$1;

    invoke-direct {v0}, Lcom/ibopro/ultra/Server$1;-><init>()V

    invoke-virtual {p0, v0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    .line 37
    invoke-virtual {p0}, Landroid/view/View;->getOnFocusChangeListener()Landroid/view/View$OnFocusChangeListener;

    move-result-object v0

    const/4 v1, 0x0

    invoke-interface {v0, p0, v1}, Landroid/view/View$OnFocusChangeListener;->onFocusChange(Landroid/view/View;Z)V

    .line 38
    return-void
.end method

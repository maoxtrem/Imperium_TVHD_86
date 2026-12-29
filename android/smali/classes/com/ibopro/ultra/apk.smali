.class public Lcom/ibopro/ultra/apk;
.super Landroid/app/Activity;

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;
.implements Landroid/view/View$OnClickListener;
.implements Landroid/view/View$OnFocusChangeListener;
.implements Lcom/android/volley/Response$ErrorListener;
.implements Lcom/android/volley/Response$Listener;
.implements Ljava/lang/Runnable;


# instance fields
.field public address:Landroid/widget/TextView;

.field public agenda:Ljava/lang/String;

.field public allowed:Lorg/json/JSONArray;

.field public back:Landroid/widget/Button;

.field public buffer:Ljava/util/concurrent/ArrayBlockingQueue;

.field public cache:Ljava/io/RandomAccessFile;

.field public cat:I

.field public category:I

.field public current:Ljava/lang/String;

.field public demo:Landroid/widget/Button;

.field public destination:Ljava/lang/String;

.field public exit:Landroid/view/View;

.field public expiry:Landroid/widget/TextView;

.field public feedback:Ljava/lang/String;

.field public fetcher:Lcom/ibopro/ultra/Highlights;

.field public form:Landroid/widget/ScrollView;

.field public home:Landroid/view/View;

.field public index:I

.field public info:Landroid/widget/TextView;

.field public input:Ljava/io/InputStream;

.field public link:Landroid/widget/EditText;

.field public links:Ljava/util/ArrayList;

.field public lists:Landroid/view/View;

.field public lite:I

.field public live:Landroid/view/View;

.field public manual:Landroid/widget/Button;

.field public mobile:Landroid/webkit/WebView;

.field public mode:I

.field public movies:Landroid/view/View;

.field public names:Ljava/util/ArrayList;

.field public offsets:Ljava/util/ArrayList;

.field public open:Landroid/widget/Button;

.field public page:I

.field public passw:Landroid/widget/EditText;

.field public pos:I

.field public problem:Ljava/lang/String;

.field public queue:Lcom/android/volley/RequestQueue;

.field public refresh:Landroid/view/View;

.field public reload:Landroid/widget/Button;

.field public scoreBuffer:Ljava/util/concurrent/ArrayBlockingQueue;

.field public scoreThread:Lcom/ibopro/ultra/Highlights;

.field public selection:I

.field public series:Landroid/view/View;

.field public selection:Ljava/lang/String;

.field public service:Landroid/widget/Button;

.field public services:Lorg/json/JSONArray;

.field public settings:Landroid/view/View;

.field public slot:I

.field public snapshot:Ljava/lang/String;

.field public sport:Landroid/view/View;

.field public status:Landroid/widget/TextView;

.field public submit:Landroid/widget/Button;

.field public summary:Landroid/widget/TextView;

.field public targetMode:I

.field public task:I

.field public theme:Ljava/lang/String;

.field public urls:Ljava/util/ArrayList;

.field public user:Landroid/widget/EditText;

.field public webHome:Landroid/webkit/WebView;

.field public welcome:Landroid/widget/TextView;


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    return-void
.end method

.method private applyImperiumTile(Landroid/view/View;)V
    .registers 8

    new-instance v0, Landroid/graphics/drawable/StateListDrawable;

    invoke-direct {v0}, Landroid/graphics/drawable/StateListDrawable;-><init>()V

    new-instance v1, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v1}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v2, -0xa3b8d5

    invoke-virtual {v1, v2}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v3, 0x41500000    # 13.0f

    invoke-virtual {v1, v3}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const/4 v4, 0x3

    const v2, -0x194379

    invoke-virtual {v1, v4, v2}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    const v4, 0x101009c

    filled-new-array {v4}, [I

    move-result-object v4

    invoke-virtual {v0, v4, v1}, Landroid/graphics/drawable/StateListDrawable;->addState([ILandroid/graphics/drawable/Drawable;)V

    new-instance v1, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v1}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v2, -0xe3e7ed

    invoke-virtual {v1, v2}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    invoke-virtual {v1, v3}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const/4 v4, 0x1

    const v2, -0x8eabd4

    invoke-virtual {v1, v4, v2}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    const/4 v4, 0x0

    new-array v4, v4, [I

    invoke-virtual {v0, v4, v1}, Landroid/graphics/drawable/StateListDrawable;->addState([ILandroid/graphics/drawable/Drawable;)V

    invoke-virtual {p1, v0}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    return-void
.end method

.method private paintLogin()V
    .registers 6

    iget-object v4, p0, Lcom/ibopro/ultra/apk;->form:Landroid/widget/ScrollView;

    if-eqz v4, :cond_31

    const-string v0, "imperium_theme"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "loginTheme"

    const-string v2, "theme_0"

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "theme_1"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_1f

    const v3, -0xd7e7f4

    goto :goto_2e

    :cond_1f
    const-string v1, "theme_2"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2b

    const v3, -0xe2d7ce

    goto :goto_2e

    :cond_2b
    const v3, -0xf4f3f1

    :goto_2e
    invoke-virtual {v4, v3}, Landroid/view/View;->setBackgroundColor(I)V

    :cond_31
    return-void
.end method

.method private preferredSource(Ljava/util/ArrayList;)I
    .registers 8

    const-string v0, "imperium_playback"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "selected_source"

    const-string v3, ""

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    :goto_f
    invoke-virtual {p1}, Ljava/util/ArrayList;->size()I

    move-result v0

    if-ge v1, v0, :cond_28

    invoke-virtual {p1, v1}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    invoke-direct {p0, v0}, Lcom/ibopro/ultra/apk;->sourceFingerprint(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_29

    add-int/lit8 v1, v1, 0x1

    goto :goto_f

    :cond_28
    const/4 v1, -0x1

    :cond_29
    return v1
.end method

.method private rememberSource(Ljava/lang/String;)V
    .registers 6

    if-eqz p1, :cond_20

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_20

    invoke-direct {p0, p1}, Lcom/ibopro/ultra/apk;->sourceFingerprint(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    const-string v0, "imperium_playback"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v2, "selected_source"

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    :cond_20
    return-void
.end method

.method private saveAppearance(Lorg/json/JSONObject;)V
    .registers 7

    const-string v0, "imperium_theme"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "tvTheme"

    const-string v2, "theme_1"

    invoke-virtual {p1, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-interface {v0, v1, v3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "loginTheme"

    const-string v2, "theme_0"

    invoke-virtual {p1, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-interface {v0, v1, v3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    invoke-direct {p0}, Lcom/ibopro/ultra/apk;->paintLogin()V

    return-void
.end method

.method private sourceFingerprint(Ljava/lang/String;)Ljava/lang/String;
    .registers 3

    sget-object v0, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v0

    invoke-static {v0}, Ljava/util/UUID;->nameUUIDFromBytes([B)Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method


# virtual methods
.method public activeText()Ljava/lang/String;
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->current:Ljava/lang/String;

    return-object v0
.end method

.method public cancelFeed()V
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->scoreThread:Lcom/ibopro/ultra/Highlights;

    if-eqz v0, :cond_c

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    const v0, 0x0

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->scoreThread:Lcom/ibopro/ultra/Highlights;

    :cond_c
    return-void
.end method

.method public cancelRead()V
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->fetcher:Lcom/ibopro/ultra/Highlights;

    if-eqz v0, :cond_c

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    const v0, 0x0

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->fetcher:Lcom/ibopro/ultra/Highlights;

    :cond_c
    return-void
.end method

.method public dispatchKeyEvent(Landroid/view/KeyEvent;)Z
    .registers 7

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getKeyCode()I

    move-result v0

    const/16 v1, 0x52

    if-ne v0, v1, :cond_11

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v0

    if-eqz v0, :cond_f

    nop

    :cond_f
    const/4 v0, 0x1

    return v0

    :cond_11
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->form:Landroid/widget/ScrollView;

    if-eqz v0, :cond_7d

    invoke-virtual {v0}, Landroid/view/View;->isShown()Z

    move-result v0

    if-eqz v0, :cond_7d

    invoke-virtual {p0}, Landroid/app/Activity;->getCurrentFocus()Landroid/view/View;

    move-result-object v0

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getKeyCode()I

    move-result v1

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v2

    const/16 v3, 0x14

    if-eq v1, v3, :cond_4a

    const/16 v3, 0x13

    if-eq v1, v3, :cond_60

    instance-of v3, v0, Landroid/widget/EditText;

    if-eqz v3, :cond_7d

    const/16 v3, 0x17

    if-eq v1, v3, :cond_3b

    const/16 v3, 0x42

    if-ne v1, v3, :cond_7d

    :cond_3b
    if-nez v2, :cond_7b

    const-string v1, "input_method"

    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/view/inputmethod/InputMethodManager;

    const/4 v3, 0x1

    invoke-virtual {v1, v0, v3}, Landroid/view/inputmethod/InputMethodManager;->showSoftInput(Landroid/view/View;I)Z

    goto :goto_7b

    :cond_4a
    iget-object v3, p0, Lcom/ibopro/ultra/apk;->service:Landroid/widget/Button;

    if-ne v0, v3, :cond_51

    iget-object v4, p0, Lcom/ibopro/ultra/apk;->user:Landroid/widget/EditText;

    goto :goto_76

    :cond_51
    iget-object v3, p0, Lcom/ibopro/ultra/apk;->user:Landroid/widget/EditText;

    if-ne v0, v3, :cond_58

    iget-object v4, p0, Lcom/ibopro/ultra/apk;->passw:Landroid/widget/EditText;

    goto :goto_76

    :cond_58
    iget-object v3, p0, Lcom/ibopro/ultra/apk;->passw:Landroid/widget/EditText;

    if-ne v0, v3, :cond_5f

    iget-object v4, p0, Lcom/ibopro/ultra/apk;->submit:Landroid/widget/Button;

    goto :goto_76

    :cond_5f
    goto :goto_7d

    :cond_60
    iget-object v3, p0, Lcom/ibopro/ultra/apk;->submit:Landroid/widget/Button;

    if-ne v0, v3, :cond_67

    iget-object v4, p0, Lcom/ibopro/ultra/apk;->passw:Landroid/widget/EditText;

    goto :goto_76

    :cond_67
    iget-object v3, p0, Lcom/ibopro/ultra/apk;->passw:Landroid/widget/EditText;

    if-ne v0, v3, :cond_6e

    iget-object v4, p0, Lcom/ibopro/ultra/apk;->user:Landroid/widget/EditText;

    goto :goto_76

    :cond_6e
    iget-object v3, p0, Lcom/ibopro/ultra/apk;->user:Landroid/widget/EditText;

    if-ne v0, v3, :cond_75

    goto :goto_7d

    :cond_75
    goto :goto_7d

    :goto_76
    if-nez v2, :cond_7b

    invoke-virtual {v4}, Landroid/view/View;->requestFocus()Z

    :cond_7b
    :goto_7b
    const/4 v0, 0x1

    return v0

    :cond_7d
    :goto_7d
    invoke-super {p0, p1}, Landroid/app/Activity;->dispatchKeyEvent(Landroid/view/KeyEvent;)Z

    move-result v0

    return v0
.end method

.method public feedbackText()Ljava/lang/String;
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    return-object v0
.end method

.method public onActivityResult(IILandroid/content/Intent;)V
    .registers 14

    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onActivityResult(IILandroid/content/Intent;)V

    const v1, 0x38

    if-ne v1, p1, :cond_1f

    const v1, 0xa

    if-ne v1, p2, :cond_13

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->lists:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->performClick()Z

    return-void

    :cond_13
    const v1, 0xb

    if-ne v1, p2, :cond_1e

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->refresh:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->performClick()Z

    return-void

    :cond_1e
    return-void

    :cond_1f
    const v1, 0x37

    if-ne v1, p1, :cond_82

    if-eqz p2, :cond_42

    const-string v8, "Abriendo lector cl\u00e1sico\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v0, 0x1

    iput v0, p0, Lcom/ibopro/ultra/apk;->task:I

    new-instance v0, Ljava/lang/Thread;

    invoke-direct {v0, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void

    :cond_42
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    :cond_82
    return-void
.end method

.method public onBackPressed()V
    .registers 11

    iget v0, p0, Lcom/ibopro/ultra/apk;->page:I

    if-eqz v0, :cond_14

    const v0, 0x0

    iput v0, p0, Lcom/ibopro/ultra/apk;->page:I

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    invoke-virtual {p0, v0}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->requestFocus()Z

    return-void

    :cond_14
    invoke-super {p0}, Landroid/app/Activity;->onBackPressed()V

    return-void
.end method

.method public onClick(Landroid/content/DialogInterface;I)V
    .registers 13

    const v0, -0x3

    if-ne v0, p2, :cond_60

    const v0, 0x4

    iput v0, p0, Lcom/ibopro/ultra/apk;->cat:I

    const-string v8, "Buscando canales deportivos\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "watch"

    const-string v8, "action"

    invoke-virtual {v4, v8, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void

    :cond_60
    if-gez p2, :cond_68

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->lists:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->performClick()Z

    return-void

    :cond_68
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->links:Ljava/util/ArrayList;

    invoke-virtual {v0, p2}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    iget v2, p0, Lcom/ibopro/ultra/apk;->mode:I

    if-eqz v2, :cond_b2

    invoke-virtual {p0}, Lcom/ibopro/ultra/apk;->cancelRead()V

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->current:Ljava/lang/String;

    invoke-direct {p0, v1}, Lcom/ibopro/ultra/apk;->rememberSource(Ljava/lang/String;)V

    iget v2, p0, Lcom/ibopro/ultra/apk;->cat:I

    iput v2, p0, Lcom/ibopro/ultra/apk;->category:I

    const-string v8, "Abriendo cat\u00e1logo\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-class v3, Lcom/ibopro/ultra/MainActivity;

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0, p0, v3}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v3, "source"

    invoke-virtual {v0, v3, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v3, "section"

    invoke-virtual {v0, v3, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;

    iget-object v5, p0, Lcom/ibopro/ultra/apk;->destination:Ljava/lang/String;

    const-string v3, "destination"

    invoke-virtual {v0, v3, v5}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const v5, 0x0

    iput-object v5, p0, Lcom/ibopro/ultra/apk;->destination:Ljava/lang/String;

    const v4, 0x37

    invoke-virtual {p0, v0, v4}, Landroid/app/Activity;->startActivityForResult(Landroid/content/Intent;I)V

    return-void

    :cond_b2
    const-string v2, "prev"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_ce

    iget v4, p0, Lcom/ibopro/ultra/apk;->index:I

    add-int/lit8 v4, v4, -0x1

    iput v4, p0, Lcom/ibopro/ultra/apk;->index:I

    const v0, 0x2

    iput v0, p0, Lcom/ibopro/ultra/apk;->task:I

    new-instance v0, Ljava/lang/Thread;

    invoke-direct {v0, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void

    :cond_ce
    const-string v2, "next"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_ea

    iget v4, p0, Lcom/ibopro/ultra/apk;->index:I

    add-int/lit8 v4, v4, 0x1

    iput v4, p0, Lcom/ibopro/ultra/apk;->index:I

    const v0, 0x2

    iput v0, p0, Lcom/ibopro/ultra/apk;->task:I

    new-instance v0, Ljava/lang/Thread;

    invoke-direct {v0, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void

    :cond_ea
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

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method

.method public onClick(Landroid/view/View;)V
    .registers 12

    iget v0, p0, Lcom/ibopro/ultra/apk;->task:I

    if-eqz v0, :cond_13

    const-string v8, "Procesando la lista\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void

    :cond_13
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->live:Landroid/view/View;

    if-ne v0, p1, :cond_72

    const v0, 0x1

    iput v0, p0, Lcom/ibopro/ultra/apk;->cat:I

    const-string v8, "Consultando listas\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "watch"

    const-string v8, "action"

    invoke-virtual {v4, v8, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void

    :cond_72
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->movies:Landroid/view/View;

    if-ne v0, p1, :cond_d1

    const v0, 0x2

    iput v0, p0, Lcom/ibopro/ultra/apk;->cat:I

    const-string v8, "Consultando listas\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "watch"

    const-string v8, "action"

    invoke-virtual {v4, v8, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void

    :cond_d1
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->sport:Landroid/view/View;

    if-ne v0, p1, :cond_f5

    new-instance v4, Landroid/app/AlertDialog$Builder;

    invoke-direct {v4, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v5, "Agenda deportiva"

    invoke-virtual {v4, v5}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    iget-object v1, p0, Lcom/ibopro/ultra/apk;->agenda:Ljava/lang/String;

    invoke-virtual {v4, v1}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    const-string v5, "Ver canales deportivos"

    const v6, 0x0

    invoke-virtual {v4, v5, p0}, Landroid/app/AlertDialog$Builder;->setNeutralButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    const-string v5, "Volver"

    invoke-virtual {v4, v5, v6}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    invoke-virtual {v4}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    return-void

    :cond_f5
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->series:Landroid/view/View;

    if-ne v0, p1, :cond_154

    const v0, 0x3

    iput v0, p0, Lcom/ibopro/ultra/apk;->cat:I

    const-string v8, "Consultando listas\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "watch"

    const-string v8, "action"

    invoke-virtual {v4, v8, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void

    :cond_154
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->lists:Landroid/view/View;

    if-ne v0, p1, :cond_173

    const v0, 0x1

    iput v0, p0, Lcom/ibopro/ultra/apk;->page:I

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->mobile:Landroid/webkit/WebView;

    if-eqz v0, :cond_168

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->mobile(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    :cond_168
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->form:Landroid/widget/ScrollView;

    invoke-virtual {p0, v0}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->user:Landroid/widget/EditText;

    invoke-virtual {v0}, Landroid/view/View;->requestFocus()Z

    return-void

    :cond_173
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->settings:Landroid/view/View;

    if-ne v0, p1, :cond_19c

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->address:Landroid/widget/TextView;

    invoke-virtual {v0}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v1

    const v2, 0x5

    const-class v3, Lcom/ibopro/ultra/MainActivity;

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0, p0, v3}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v3, "source"

    invoke-virtual {v0, v3, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v3, "section"

    invoke-virtual {v0, v3, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;

    const v4, 0x38

    invoke-virtual {p0, v0, v4}, Landroid/app/Activity;->startActivityForResult(Landroid/content/Intent;I)V

    return-void

    :cond_19c
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->refresh:Landroid/view/View;

    if-ne v0, p1, :cond_1fc

    const v0, 0x0

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->current:Ljava/lang/String;

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->links:Ljava/util/ArrayList;

    iput v0, p0, Lcom/ibopro/ultra/apk;->index:I

    iput v0, p0, Lcom/ibopro/ultra/apk;->category:I

    iput v0, p0, Lcom/ibopro/ultra/apk;->cat:I

    const-string v8, "Actualizando listas, servicios, agenda y tema\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void

    :cond_1fc
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->exit:Landroid/view/View;

    if-ne v0, p1, :cond_204

    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    return-void

    :cond_204
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->back:Landroid/widget/Button;

    if-ne v0, p1, :cond_218

    const v0, 0x0

    iput v0, p0, Lcom/ibopro/ultra/apk;->page:I

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    invoke-virtual {p0, v0}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->requestFocus()Z

    return-void

    :cond_218
    const v0, 0x0

    iput v0, p0, Lcom/ibopro/ultra/apk;->cat:I

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->demo:Landroid/widget/Button;

    if-ne v0, p1, :cond_277

    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "demo"

    const-string v8, "action"

    invoke-virtual {v4, v8, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, ""

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void

    :cond_277
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->open:Landroid/widget/Button;

    if-ne v0, p1, :cond_2d1

    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "open"

    const-string v8, "action"

    invoke-virtual {v4, v8, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, ""

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void

    :cond_2d1
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->reload:Landroid/widget/Button;

    if-ne v0, p1, :cond_332

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->passw:Landroid/widget/EditText;

    const-string v8, ""

    invoke-virtual {v0, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->user:Landroid/widget/EditText;

    const-string v8, ""

    invoke-virtual {v0, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-string v8, "Actualizando\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void

    :cond_332
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->manual:Landroid/widget/Button;

    if-ne v0, p1, :cond_3a4

    iget-object v1, p0, Lcom/ibopro/ultra/apk;->link:Landroid/widget/EditText;

    invoke-virtual {v1}, Landroid/view/View;->getVisibility()I

    move-result v2

    if-eqz v2, :cond_34d

    const v2, 0x0

    invoke-virtual {v1, v2}, Landroid/view/View;->setVisibility(I)V

    invoke-virtual {v1}, Landroid/view/View;->requestFocus()Z

    const-string v8, "HLS / M3U  - Abrir"

    invoke-virtual {v0, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void

    :cond_34d
    invoke-virtual {v1}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v3

    iput-object v3, p0, Lcom/ibopro/ultra/apk;->current:Ljava/lang/String;

    const/4 v2, 0x0

    iput v2, p0, Lcom/ibopro/ultra/apk;->category:I

    iput v2, p0, Lcom/ibopro/ultra/apk;->cat:I

    const-string v8, "Abriendo lector cl\u00e1sico\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v0, 0x1

    iput v0, p0, Lcom/ibopro/ultra/apk;->task:I

    new-instance v0, Ljava/lang/Thread;

    invoke-direct {v0, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    nop

    return-void

    :cond_3a4
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->services:Lorg/json/JSONArray;

    if-eqz v0, :cond_481

    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v1

    if-eqz v1, :cond_481

    iget-object v2, p0, Lcom/ibopro/ultra/apk;->service:Landroid/widget/Button;

    if-ne v2, p1, :cond_3f5

    iget v3, p0, Lcom/ibopro/ultra/apk;->pos:I

    add-int/lit8 v3, v3, 0x1

    if-lt v3, v1, :cond_3bb

    const v3, 0x0

    :cond_3bb
    iput v3, p0, Lcom/ibopro/ultra/apk;->pos:I

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->services:Lorg/json/JSONArray;

    iget v1, p0, Lcom/ibopro/ultra/apk;->pos:I

    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    const-string v8, "label"

    invoke-virtual {v2, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    iget-object v4, p0, Lcom/ibopro/ultra/apk;->service:Landroid/widget/Button;

    invoke-virtual {v4, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-string v8, "notice"

    invoke-virtual {v2, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    iget-object v4, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v4, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v1, 0x1

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->services:Lorg/json/JSONArray;

    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v2

    if-eq v2, v1, :cond_3f4

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->passw:Landroid/widget/EditText;

    const-string v8, ""

    invoke-virtual {v0, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->user:Landroid/widget/EditText;

    const-string v8, ""

    invoke-virtual {v0, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    :cond_3f4
    return-void

    :cond_3f5
    iget v1, p0, Lcom/ibopro/ultra/apk;->pos:I

    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    const-string v8, "id"

    invoke-virtual {v2, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    iget-object v3, p0, Lcom/ibopro/ultra/apk;->selection:Ljava/lang/String;
    if-nez v3, :selected_service
    const-string v3, "auto"
    :selected_service
    const-string v8, "service"

    invoke-virtual {v4, v8, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->user:Landroid/widget/EditText;

    invoke-virtual {v0}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    if-eqz v2, :cond_490

    const-string v8, "user"

    invoke-virtual {v4, v8, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->passw:Landroid/widget/EditText;

    invoke-virtual {v0}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    if-eqz v2, :cond_490

    const-string v8, "password"

    invoke-virtual {v4, v8, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, "Preparando la lista\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void

    :cond_481
    const-string v8, "Servicio no disponible. Vuelve a intentarlo."

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void

    :cond_490
    const-string v8, "Escribe tu usuario y contrase\u00f1a."

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method

.method public onCreate(Landroid/os/Bundle;)V
    .registers 12

    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    invoke-static {p0}, Lcom/ibopro/ultra/Server;->gate(Landroid/app/Activity;)Z

    move-result v0

    if-eqz v0, :cond_a

    return-void

    :cond_a
    :try_start_a
    invoke-virtual {p0}, Lcom/ibopro/ultra/apk;->openMenu()V
    :try_end_d
    .catchall {:try_start_a .. :try_end_d} :catchall_e

    return-void

    :catchall_e
    move-exception v0

    new-instance v1, Landroid/widget/LinearLayout;

    invoke-direct {v1, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const v3, 0x11

    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->setGravity(I)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v8, "Imperium TVHD  \u00b7  E53-A  \u00b7  No se pudo iniciar el men\u00fa"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Class;->getName()Ljava/lang/String;

    move-result-object v5

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    invoke-virtual {p0, v1}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V

    return-void
.end method

.method public onDestroy()V
    .registers 11

    invoke-virtual {p0}, Lcom/ibopro/ultra/apk;->cancelFeed()V

    invoke-virtual {p0}, Lcom/ibopro/ultra/apk;->cancelRead()V

    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V

    return-void
.end method

.method public onErrorResponse(Lcom/android/volley/VolleyError;)V
    .registers 12

    const-string v8, "No hubo respuesta. Revisa la red, el servicio y tus datos."

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method

.method public onFocusChange(Landroid/view/View;Z)V
    .registers 13

    check-cast p1, Landroid/widget/TextView;

    if-eqz p2, :cond_28

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x1fa5bddc

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x4

    const v6, -0x194379

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {p1, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x71a3a

    invoke-virtual {p1, v5}, Landroid/widget/TextView;->setTextColor(I)V

    return-void

    :cond_28
    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {p1, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {p1, v5}, Landroid/widget/TextView;->setTextColor(I)V

    return-void
.end method

.method public onResponse(Ljava/lang/Object;)V
    .registers 12

    :try_start_0
    invoke-virtual {p0, p1}, Lcom/ibopro/ultra/apk;->parseReply(Ljava/lang/Object;)V
    :try_end_3
    .catchall {:try_start_0 .. :try_end_3} :catchall_4

    return-void

    :catchall_4
    move-exception v0

    const-string v8, "E53-P \u00b7 Respuesta del panel no reconocida. Pulsa Recargar."

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method

.method public openAt(IILjava/lang/String;)V
    .registers 14
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iput p1, p0, Lcom/ibopro/ultra/apk;->slot:I

    iput p2, p0, Lcom/ibopro/ultra/apk;->targetMode:I

    iput-object p3, p0, Lcom/ibopro/ultra/apk;->destination:Ljava/lang/String;

    const v0, 0x9

    iput v0, p0, Lcom/ibopro/ultra/apk;->selection:I

    invoke-virtual {p0, p0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void
.end method

.method public openMenu()V
    .registers 11

    const v2, 0x1

    invoke-virtual {p0, v2}, Landroid/app/Activity;->requestWindowFeature(I)Z

    invoke-virtual {p0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    move-result-object v2

    const v3, 0x400

    invoke-virtual {v2, v3}, Landroid/view/Window;->addFlags(I)V

    :try_start_10
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    const v3, -0xf4f3f1

    invoke-virtual {v0, v3}, Landroid/view/View;->setBackgroundColor(I)V

    const v3, 0x1c

    const v4, 0x8

    invoke-virtual {v0, v3, v4, v3, v4}, Landroid/view/View;->setPadding(IIII)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->expiry:Landroid/widget/TextView;

    const-string v8, "Imperium TVHD   \u00b7   87"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x15

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setGravity(I)V

    const v3, -0x346ecd

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41400000    # 12.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x41000000    # 8.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/ImageView;

    invoke-direct {v2, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v3, 0x7f08010c

    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setImageResource(I)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x41c00000    # 24.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v1, Landroid/widget/LinearLayout;

    invoke-direct {v1, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x0

    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x42500000    # 52.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v1, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->live:Landroid/view/View;

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setGravity(I)V

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/apk;->applyImperiumTile(Landroid/view/View;)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x66

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v1, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/ImageView;

    invoke-direct {v3, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v4, 0x7f0801fa

    invoke-virtual {v3, v4}, Landroid/widget/ImageView;->setImageResource(I)V

    const v4, 0xe

    invoke-virtual {v3, v4, v4, v4, v4}, Landroid/view/View;->setPadding(IIII)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f2e147b    # 0.68f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x3

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/TextView;

    invoke-direct {v3, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v8, "En vivo"

    invoke-virtual {v3, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v4, 0x11

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setGravity(I)V

    const v4, -0x1

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextColor(I)V

    const v4, 0x41a00000    # 20.0f

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3ea3d70a    # 0.32f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x2

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v9, Landroid/widget/LinearLayout;

    invoke-direct {v9, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v9, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f0f5c29    # 0.56f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v1, v9, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->movies:Landroid/view/View;

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setGravity(I)V

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/apk;->applyImperiumTile(Landroid/view/View;)V

    const v3, 0x66

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x66

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x67

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/ImageView;

    invoke-direct {v3, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v4, 0x7f0801ac

    invoke-virtual {v3, v4}, Landroid/widget/ImageView;->setImageResource(I)V

    const v4, 0x7

    invoke-virtual {v3, v4, v4, v4, v4}, Landroid/view/View;->setPadding(IIII)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f2e147b    # 0.68f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x3

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/TextView;

    invoke-direct {v3, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v8, "Pel\u00edculas"

    invoke-virtual {v3, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v4, 0x11

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setGravity(I)V

    const v4, -0x1

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextColor(I)V

    const v4, 0x41500000    # 13.0f

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3ea3d70a    # 0.32f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x2

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->sport:Landroid/view/View;

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setGravity(I)V

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/apk;->applyImperiumTile(Landroid/view/View;)V

    const v3, 0x67

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x66

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x67

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/ImageView;

    invoke-direct {v3, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v4, 0x7f080077

    invoke-virtual {v3, v4}, Landroid/widget/ImageView;->setImageResource(I)V

    const v4, 0x7

    invoke-virtual {v3, v4, v4, v4, v4}, Landroid/view/View;->setPadding(IIII)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f2e147b    # 0.68f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x3

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/TextView;

    invoke-direct {v3, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v8, "Deportes"

    invoke-virtual {v3, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v4, 0x11

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setGravity(I)V

    const v4, -0x1

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextColor(I)V

    const v4, 0x41500000    # 13.0f

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3ea3d70a    # 0.32f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x2

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v9, Landroid/widget/LinearLayout;

    invoke-direct {v9, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v9, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f0f5c29    # 0.56f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v1, v9, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->series:Landroid/view/View;

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setGravity(I)V

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/apk;->applyImperiumTile(Landroid/view/View;)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x66

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x6a

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/ImageView;

    invoke-direct {v3, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v4, 0x7f08014b

    invoke-virtual {v3, v4}, Landroid/widget/ImageView;->setImageResource(I)V

    const v4, 0x7

    invoke-virtual {v3, v4, v4, v4, v4}, Landroid/view/View;->setPadding(IIII)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f2e147b    # 0.68f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x3

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/TextView;

    invoke-direct {v3, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v8, "Series"

    invoke-virtual {v3, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v4, 0x11

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setGravity(I)V

    const v4, -0x1

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextColor(I)V

    const v4, 0x41500000    # 13.0f

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3ea3d70a    # 0.32f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x2

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->lists:Landroid/view/View;

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setGravity(I)V

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/apk;->applyImperiumTile(Landroid/view/View;)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x67

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x6b

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/ImageView;

    invoke-direct {v3, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v4, 0x7f08008c

    invoke-virtual {v3, v4}, Landroid/widget/ImageView;->setImageResource(I)V

    const v4, 0x7

    invoke-virtual {v3, v4, v4, v4, v4}, Landroid/view/View;->setPadding(IIII)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f2e147b    # 0.68f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x3

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/TextView;

    invoke-direct {v3, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v8, "Listas"

    invoke-virtual {v3, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v4, 0x11

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setGravity(I)V

    const v4, -0x1

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextColor(I)V

    const v4, 0x41500000    # 13.0f

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3ea3d70a    # 0.32f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x2

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v9, Landroid/widget/LinearLayout;

    invoke-direct {v9, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v9, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f6147ae    # 0.88f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v1, v9, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->settings:Landroid/view/View;

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setGravity(I)V

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/apk;->applyImperiumTile(Landroid/view/View;)V

    const v3, 0x6a

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x6a

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x6a

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x6b

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/ImageView;

    invoke-direct {v3, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v4, 0x7f08013f

    invoke-virtual {v3, v4}, Landroid/widget/ImageView;->setImageResource(I)V

    const v4, 0x7

    invoke-virtual {v3, v4, v4, v4, v4}, Landroid/view/View;->setPadding(IIII)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3e99999a    # 0.3f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x4

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/TextView;

    invoke-direct {v3, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v8, "Ajustes"

    invoke-virtual {v3, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v4, 0x13

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setGravity(I)V

    const v4, -0x1

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextColor(I)V

    const v4, 0x41500000    # 13.0f

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f333333    # 0.7f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x2

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->refresh:Landroid/view/View;

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setGravity(I)V

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/apk;->applyImperiumTile(Landroid/view/View;)V

    const v3, 0x6b

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x6b

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x6a

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x6c

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/ImageView;

    invoke-direct {v3, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v4, 0x7f0801e5

    invoke-virtual {v3, v4}, Landroid/widget/ImageView;->setImageResource(I)V

    const v4, 0x7

    invoke-virtual {v3, v4, v4, v4, v4}, Landroid/view/View;->setPadding(IIII)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3e99999a    # 0.3f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x4

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/TextView;

    invoke-direct {v3, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v8, "Recargar"

    invoke-virtual {v3, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v4, 0x13

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setGravity(I)V

    const v4, -0x1

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextColor(I)V

    const v4, 0x41500000    # 13.0f

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f333333    # 0.7f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x2

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->exit:Landroid/view/View;

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setGravity(I)V

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/apk;->applyImperiumTile(Landroid/view/View;)V

    const v3, 0x6c

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x6c

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x6b

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x6c

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/ImageView;

    invoke-direct {v3, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v4, 0x7f0800b6

    invoke-virtual {v3, v4}, Landroid/widget/ImageView;->setImageResource(I)V

    const v4, 0x7

    invoke-virtual {v3, v4, v4, v4, v4}, Landroid/view/View;->setPadding(IIII)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3e99999a    # 0.3f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x4

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Landroid/widget/TextView;

    invoke-direct {v3, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v8, "Salir"

    invoke-virtual {v3, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v4, 0x13

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setGravity(I)V

    const v4, -0x1

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextColor(I)V

    const v4, 0x41500000    # 13.0f

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f333333    # 0.7f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x2

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v2, v3, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->summary:Landroid/widget/TextView;

    const-string v8, ""

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setGravity(I)V

    const v3, -0x7da2df

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41400000    # 12.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x41000000    # 8.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    const-string v8, "v76"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x15

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setGravity(I)V

    const v3, -0xa7bbdc

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41400000    # 12.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x41000000    # 8.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V
    :try_end_6d5
    .catchall {:try_start_10 .. :try_end_6d5} :catchall_6d7

    goto/16 :goto_c35

    :catchall_6d7
    move-exception v0

    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    const v3, -0xf4f3f1

    invoke-virtual {v0, v3}, Landroid/view/View;->setBackgroundColor(I)V

    const v3, 0x1c

    const v4, 0x8

    invoke-virtual {v0, v3, v4, v3, v4}, Landroid/view/View;->setPadding(IIII)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->expiry:Landroid/widget/TextView;

    const-string v8, "Imperium TVHD   \u00b7   87"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x15

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setGravity(I)V

    const v3, -0x346ecd

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41400000    # 12.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x41000000    # 8.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/ImageView;

    invoke-direct {v2, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v3, 0x7f08010c

    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setImageResource(I)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x41a80000    # 21.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v1, Landroid/widget/LinearLayout;

    invoke-direct {v1, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x0

    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x42540000    # 53.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v1, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->live:Landroid/view/View;

    const-string v8, "\u25b7   TV en vivo"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3, v3, v3, v3}, Landroid/view/View;->setPadding(IIII)V

    const v3, 0x41a00000    # 20.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x66

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v1, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v9, Landroid/widget/LinearLayout;

    invoke-direct {v9, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v9, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f2e147b    # 0.68f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v1, v9, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->movies:Landroid/view/View;

    const-string v8, "\u25c9  Pel\u00edculas"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3, v3, v3, v3}, Landroid/view/View;->setPadding(IIII)V

    const v3, 0x41600000    # 14.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v3, 0x66

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x66

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x67

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->sport:Landroid/view/View;

    const-string v8, "\u26bd  Agenda deportiva"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3, v3, v3, v3}, Landroid/view/View;->setPadding(IIII)V

    const v3, 0x41600000    # 14.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v3, 0x67

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x65

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x66

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x67

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v9, Landroid/widget/LinearLayout;

    invoke-direct {v9, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v9, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f2e147b    # 0.68f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v1, v9, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->series:Landroid/view/View;

    const-string v8, "\u25a4  Series"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3, v3, v3, v3}, Landroid/view/View;->setPadding(IIII)V

    const v3, 0x41600000    # 14.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x66

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x6a

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->lists:Landroid/view/View;

    const-string v8, "\u2261   Listas"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3, v3, v3, v3}, Landroid/view/View;->setPadding(IIII)V

    const v3, 0x41600000    # 14.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x67

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x6b

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v9, Landroid/widget/LinearLayout;

    invoke-direct {v9, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v9, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const v4, 0x0

    const v5, -0x1

    const v6, 0x3f547ae1    # 0.83f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v1, v9, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->settings:Landroid/view/View;

    const-string v8, "\u2699  Ajustes"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3, v3, v3, v3}, Landroid/view/View;->setPadding(IIII)V

    const v3, 0x41600000    # 14.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v3, 0x6a

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x6a

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x6a

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x6b

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->refresh:Landroid/view/View;

    const-string v8, "\u21bb  Recargar"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3, v3, v3, v3}, Landroid/view/View;->setPadding(IIII)V

    const v3, 0x41600000    # 14.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v3, 0x6b

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x6b

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x6a

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x6c

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->exit:Landroid/view/View;

    const-string v8, "\u00d7  Salir"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3, v3, v3, v3}, Landroid/view/View;->setPadding(IIII)V

    const v3, 0x41600000    # 14.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v3, 0x6c

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const v3, 0x69

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusLeftId(I)V

    const v3, 0x6c

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusRightId(I)V

    const v3, 0x6b

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusUpId(I)V

    const v3, 0x6c

    invoke-virtual {v2, v3}, Landroid/view/View;->setNextFocusDownId(I)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x3f800000    # 1.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const v4, 0x6

    invoke-virtual {v7, v4, v4, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {v9, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->summary:Landroid/widget/TextView;

    const-string v8, ""

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setGravity(I)V

    const v3, -0x11357a

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41400000    # 12.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x41100000    # 9.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    const-string v8, "Modo compatible   \u00b7   v76"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setGravity(I)V

    const v3, -0xa7bbdc

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41400000    # 12.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v4, -0x1

    const v5, 0x0

    const v6, 0x41100000    # 9.0f

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v4, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v7}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    :goto_c35
    new-instance v0, Landroid/widget/ScrollView;

    invoke-direct {v0, p0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    new-instance v1, Landroid/widget/LinearLayout;

    invoke-direct {v1, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const v2, 0x1

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setOrientation(I)V

    const v2, -0xf4f3f1

    invoke-virtual {v0, v2}, Landroid/view/View;->setBackgroundColor(I)V

    const v2, 0x26

    const v3, 0xe

    invoke-virtual {v1, v2, v3, v2, v3}, Landroid/view/View;->setPadding(IIII)V

    invoke-static {p0, v0, v1}, Lcom/ibopro/ultra/Pair;->layout(Lcom/ibopro/ultra/apk;Landroid/widget/ScrollView;Landroid/widget/LinearLayout;)V

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->form:Landroid/widget/ScrollView;

    invoke-direct {p0}, Lcom/ibopro/ultra/apk;->paintLogin()V

    new-instance v2, Landroid/widget/ImageView;

    invoke-direct {v2, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setAdjustViewBounds(Z)V

    const v3, 0x68

    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setMaxHeight(I)V

    const v3, 0x7f08010c

    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setImageResource(I)V

    invoke-virtual {v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    invoke-static {p0}, Lcom/android/volley/toolbox/Volley;->newRequestQueue(Landroid/content/Context;)Lcom/android/volley/RequestQueue;

    move-result-object v5

    iput-object v5, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->back:Landroid/widget/Button;

    const-string v8, "\u2039   Volver al inicio"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    const v3, -0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->welcome:Landroid/widget/TextView;

    const-string v8, "Imperium TVHD"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, -0x194390

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->address:Landroid/widget/TextView;

    const-string v8, "MAC y clave pendientes \u00b7 Actualizar servicios"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, -0x153375

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const/4 v3, 0x0

    const/16 v4, 0x8

    invoke-virtual {v2, v3, v4, v3, v4}, Landroid/view/View;->setPadding(IIII)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->open:Landroid/widget/Button;

    const-string v8, "Abrir mis listas  \u00b7  Activaci\u00f3n por MAC"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    const v3, -0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->demo:Landroid/widget/Button;

    const-string v8, "Continuar con la demo"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    const v3, -0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    const-string v8, ""

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, -0xe3074

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    invoke-virtual {v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    const-string v8, "Accede con tu cuenta"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const v3, -0x194390

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41b00000    # 22.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    invoke-virtual {v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->service:Landroid/widget/Button;

    const/16 v3, 0x8
    invoke-virtual {v2,v3}, Landroid/view/View;->setVisibility(I)V
    const-string v8, "Servicio"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    const v3, -0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    new-instance v2, Landroid/widget/EditText;

    invoke-direct {v2, p0}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->user:Landroid/widget/EditText;

    invoke-static {v2}, Lcom/ibopro/ultra/Pair;->style(Landroid/widget/EditText;)V

    invoke-static {v2}, Lcom/ibopro/ultra/LoginEye;->field(Landroid/widget/EditText;)V

    const-string v3, "Usuario"

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setHint(Ljava/lang/CharSequence;)V

    const v3, -0xc8d5ea

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setHintTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setSingleLine(Z)V

    const v3, 0x80001

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setInputType(I)V

    const v3, -0xe2e9f4

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    invoke-virtual {v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    new-instance v2, Landroid/widget/EditText;

    invoke-direct {v2, p0}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->passw:Landroid/widget/EditText;

    invoke-static {v2}, Lcom/ibopro/ultra/Pair;->style(Landroid/widget/EditText;)V

    invoke-static {v2}, Lcom/ibopro/ultra/LoginEye;->field(Landroid/widget/EditText;)V

    const-string v3, "Contrase\u00f1a"

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setHint(Ljava/lang/CharSequence;)V

    const v3, -0xc8d5ea

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setHintTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setSingleLine(Z)V

    const v3, 0x81

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setInputType(I)V

    const v3, -0xe2e9f4

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    invoke-static {v1, v2}, Lcom/ibopro/ultra/LoginEye;->attach(Landroid/widget/LinearLayout;Landroid/widget/EditText;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->submit:Landroid/widget/Button;

    const-string v8, "Iniciar sesi\u00f3n"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    const v3, -0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    invoke-virtual {v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->reload:Landroid/widget/Button;

    const-string v8, "Actualizar servicios"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    const v3, -0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->manual:Landroid/widget/Button;

    const-string v8, "Otra opci\u00f3n: enlace M3U"

    invoke-virtual {v2, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    new-instance v4, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    const v5, -0x37d5dee9

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    const v5, 0x41500000    # 13.0f

    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    const v5, 0x2

    const v6, -0x7f5784bf

    invoke-virtual {v4, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    invoke-virtual {v2, v4}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const v5, -0x131c33

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    const v3, -0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    new-instance v2, Landroid/widget/EditText;

    invoke-direct {v2, p0}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->link:Landroid/widget/EditText;

    invoke-static {v2}, Lcom/ibopro/ultra/Pair;->style(Landroid/widget/EditText;)V

    const-string v3, "Enlace M3U completo"

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setHint(Ljava/lang/CharSequence;)V

    const v3, -0xc8d5ea

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setHintTextColor(I)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setSingleLine(Z)V

    const v3, 0x80001

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setInputType(I)V

    const v3, -0xe2e9f4

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    const v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const v3, 0x8

    invoke-virtual {v2, v3}, Landroid/view/View;->setVisibility(I)V

    const v0, 0x0

    iput v0, p0, Lcom/ibopro/ultra/apk;->page:I

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    invoke-virtual {p0, v0}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->requestFocus()Z

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    const v1, 0x8

    iput v1, p0, Lcom/ibopro/ultra/apk;->task:I

    invoke-virtual {v0, p0}, Landroid/view/View;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method public parseReply(Ljava/lang/Object;)V
    .registers 12

    iget v0, p0, Lcom/ibopro/ultra/apk;->task:I

    if-eqz v0, :cond_5

    return-void

    :cond_5
    check-cast p1, Lorg/json/JSONObject;
    invoke-static {p0,p1}, Lcom/ibopro/ultra/ServicePicker;->show(Lcom/ibopro/ultra/apk;Lorg/json/JSONObject;)Z
    move-result v0
    if-eqz v0, :normal_reply
    return-void
    :normal_reply
    const-string v8, "display"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_18

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->address:Landroid/widget/TextView;

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    :cond_18
    const-string v8, "error"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_33

    const-string v8, "error"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void

    :cond_33
    const-string v8, "video"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_71

    const-string v8, "video"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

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

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void

    :cond_71
    const-string v8, "playlist"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_ce

    const-string v8, "playlist"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0}, Lcom/ibopro/ultra/apk;->cancelRead()V

    const-string v8, "demoExpires"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_90

    const-string v8, "{\"kind\":\"demo\",\"m3u\":true}"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->destination:Ljava/lang/String;

    const/4 v2, 0x1

    goto :goto_9a

    :cond_90
    iput-object v1, p0, Lcom/ibopro/ultra/apk;->current:Ljava/lang/String;

    invoke-direct {p0, v1}, Lcom/ibopro/ultra/apk;->rememberSource(Ljava/lang/String;)V

    iget v2, p0, Lcom/ibopro/ultra/apk;->cat:I

    if-nez v2, :cond_9a

    const/4 v2, 0x1

    :cond_9a
    :goto_9a
    iput v2, p0, Lcom/ibopro/ultra/apk;->category:I

    const-string v8, "Abriendo cat\u00e1logo\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-class v3, Lcom/ibopro/ultra/MainActivity;

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0, p0, v3}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v3, "source"

    invoke-virtual {v0, v3, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v3, "section"

    invoke-virtual {v0, v3, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;

    iget-object v5, p0, Lcom/ibopro/ultra/apk;->destination:Ljava/lang/String;

    const-string v3, "destination"

    invoke-virtual {v0, v3, v5}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const v5, 0x0

    iput-object v5, p0, Lcom/ibopro/ultra/apk;->destination:Ljava/lang/String;

    const v4, 0x37

    invoke-virtual {p0, v0, v4}, Landroid/app/Activity;->startActivityForResult(Landroid/content/Intent;I)V

    return-void

    :cond_ce
    const-string v8, "lists"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_155

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    const v1, 0x1090003

    new-instance v2, Landroid/widget/ArrayAdapter;

    invoke-direct {v2, p0, v1}, Landroid/widget/ArrayAdapter;-><init>(Landroid/content/Context;I)V

    new-instance v3, Ljava/util/ArrayList;

    invoke-direct {v3}, Ljava/util/ArrayList;-><init>()V

    const v4, 0x0

    :cond_ea
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v5

    if-ge v4, v5, :cond_10d

    invoke-virtual {v0, v4}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    const-string v8, "label"

    invoke-virtual {v6, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v2, v7}, Landroid/widget/ArrayAdapter;->add(Ljava/lang/Object;)V

    const-string v8, "link"

    invoke-virtual {v6, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v3, v7}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    add-int/lit8 v4, v4, 0x1

    const v7, 0x0

    if-eqz v7, :cond_ea

    :cond_10d
    iget v4, p0, Lcom/ibopro/ultra/apk;->cat:I

    const/4 v5, 0x1

    if-ne v4, v5, :cond_121

    invoke-direct {p0, v3}, Lcom/ibopro/ultra/apk;->preferredSource(Ljava/util/ArrayList;)I

    move-result v4

    if-ltz v4, :cond_121

    iput-object v3, p0, Lcom/ibopro/ultra/apk;->links:Ljava/util/ArrayList;

    iput v5, p0, Lcom/ibopro/ultra/apk;->mode:I

    const/4 v5, 0x0

    invoke-virtual {p0, v5, v4}, Lcom/ibopro/ultra/apk;->onClick(Landroid/content/DialogInterface;I)V

    return-void

    :cond_121
    const-string v8, "Selecciona tu lista."

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iput-object v3, p0, Lcom/ibopro/ultra/apk;->links:Ljava/util/ArrayList;

    const v4, 0x1

    iput v4, p0, Lcom/ibopro/ultra/apk;->mode:I

    new-instance v4, Landroid/app/AlertDialog$Builder;

    invoke-direct {v4, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    iget-object v5, p0, Lcom/ibopro/ultra/apk;->address:Landroid/widget/TextView;

    invoke-virtual {v5}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object v5

    const-string v6, "Mis listas\n"

    filled-new-array {v6, v5}, [Ljava/lang/CharSequence;

    move-result-object v5

    invoke-static {v5}, Landroid/text/TextUtils;->concat([Ljava/lang/CharSequence;)Ljava/lang/CharSequence;

    move-result-object v5

    invoke-virtual {v4, v5}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    invoke-virtual {v4, v2, p0}, Landroid/app/AlertDialog$Builder;->setAdapter(Landroid/widget/ListAdapter;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    invoke-virtual {v4}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    return-void

    :cond_155
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v8, "sources"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v2

    iput-object v2, p0, Lcom/ibopro/ultra/apk;->allowed:Lorg/json/JSONArray;

    invoke-direct {p0, p1}, Lcom/ibopro/ultra/apk;->saveAppearance(Lorg/json/JSONObject;)V

    const-string v8, "tvTheme"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v8, "tvTheme"

    invoke-virtual {v4, v8, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, "agenda"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v8, "agenda"

    invoke-virtual {v4, v8, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, "expiry"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v8, "expiry"

    invoke-virtual {v4, v8, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, "summary"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v8, "summary"

    invoke-virtual {v4, v8, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, "welcome"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v8, "welcome"

    invoke-virtual {v4, v8, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, "sources"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v8, "sources"

    invoke-virtual {v4, v8, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-virtual {v4}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v1

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->snapshot:Ljava/lang/String;

    const-string v1, ""

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    invoke-virtual {p0}, Lcom/ibopro/ultra/apk;->showDashboard()V

    const-string v8, "agenda"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->agenda:Ljava/lang/String;

    const-string v8, "welcome"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->welcome:Landroid/widget/TextView;

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-string v8, "summary"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->summary:Landroid/widget/TextView;

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-string v8, "expiry"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->expiry:Landroid/widget/TextView;

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-string v8, "services"

    invoke-virtual {p1, v8}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->services:Lorg/json/JSONArray;

    if-eqz v0, :cond_22d

    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v1

    if-eqz v1, :cond_22d

    const v2, 0x0

    iput v2, p0, Lcom/ibopro/ultra/apk;->pos:I

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->services:Lorg/json/JSONArray;

    iget v1, p0, Lcom/ibopro/ultra/apk;->pos:I

    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    const-string v8, "label"

    invoke-virtual {v2, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    iget-object v4, p0, Lcom/ibopro/ultra/apk;->service:Landroid/widget/Button;

    invoke-virtual {v4, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-string v8, "notice"

    invoke-virtual {v2, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    const-string v3, ""

    iget-object v4, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v4, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    const-string v8, "Actualizado"

    invoke-virtual {v0, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->allowed:Lorg/json/JSONArray;

    if-eqz v0, :cond_223

    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v1

    if-nez v1, :cond_22c

    :cond_223
    iget v1, p0, Lcom/ibopro/ultra/apk;->page:I

    if-nez v1, :cond_22c

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->lists:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->performClick()Z

    :cond_22c
    return-void

    :cond_22d
    const-string v8, "Servicio no disponible. Vuelve a intentarlo."

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method

.method public pick(I)V
    .registers 12
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iput p1, p0, Lcom/ibopro/ultra/apk;->selection:I

    invoke-virtual {p0, p0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void
.end method

.method public pollFeed()Ljava/lang/String;
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v1, p0, Lcom/ibopro/ultra/apk;->scoreBuffer:Ljava/util/concurrent/ArrayBlockingQueue;

    if-eqz v1, :cond_b

    invoke-virtual {v1}, Ljava/util/concurrent/ArrayBlockingQueue;->poll()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    return-object v0

    :cond_b
    const-string v0, "!"

    return-object v0
.end method

.method public pollRead()Ljava/lang/String;
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v1, p0, Lcom/ibopro/ultra/apk;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    if-eqz v1, :cond_b

    invoke-virtual {v1}, Ljava/util/concurrent/ArrayBlockingQueue;->poll()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    return-object v0

    :cond_b
    const-string v0, "!"

    return-object v0
.end method

.method public readCompat()V
    .registers 11

    iget v0, p0, Lcom/ibopro/ultra/apk;->task:I

    const v1, 0x7

    if-eq v0, v1, :cond_25

    :try_start_7
    invoke-static {p0}, Lcom/ibopro/ultra/StreamPage;->read(Lcom/ibopro/ultra/apk;)V
    :try_end_a
    .catchall {:try_start_7 .. :try_end_a} :catchall_b

    return-void

    :catchall_b
    move-exception v0

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Class;->getName()Ljava/lang/String;

    move-result-object v2

    const-string v3, "E53-L \u00b7 "

    invoke-virtual {v3, v2}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    iput-object v4, p0, Lcom/ibopro/ultra/apk;->problem:Ljava/lang/String;

    const v0, 0x7

    iput v0, p0, Lcom/ibopro/ultra/apk;->task:I

    invoke-virtual {p0, p0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void

    :cond_25
    const v0, 0x0

    iput v0, p0, Lcom/ibopro/ultra/apk;->task:I

    iget-object v1, p0, Lcom/ibopro/ultra/apk;->problem:Ljava/lang/String;

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method

.method public redeemQr(Ljava/lang/String;Ljava/lang/String;)V
    .registers 13

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->form:Landroid/widget/ScrollView;

    invoke-virtual {v0}, Landroid/view/View;->isShown()Z

    move-result v0

    if-nez v0, :cond_9

    return-void

    :cond_9
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v8, "qrId"

    invoke-virtual {v4, v8, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, "qrKey"

    invoke-virtual {v4, v8, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, "Preparando la lista\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void
.end method

.method public run()V
    .registers 11

    iget v0, p0, Lcom/ibopro/ultra/apk;->selection:I

    if-eqz v0, :cond_ca

    const v1, 0x0

    iput v1, p0, Lcom/ibopro/ultra/apk;->selection:I

    const v2, 0x9

    if-ne v0, v2, :cond_71

    iget-object v3, p0, Lcom/ibopro/ultra/apk;->allowed:Lorg/json/JSONArray;

    if-eqz v3, :cond_62

    iget v4, p0, Lcom/ibopro/ultra/apk;->slot:I

    invoke-virtual {v3, v4}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v5

    if-eqz v5, :cond_62

    const-string v8, "url"

    invoke-virtual {v5, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iget v2, p0, Lcom/ibopro/ultra/apk;->targetMode:I

    iput v2, p0, Lcom/ibopro/ultra/apk;->cat:I

    invoke-virtual {p0}, Lcom/ibopro/ultra/apk;->cancelRead()V

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->current:Ljava/lang/String;

    invoke-direct {p0, v1}, Lcom/ibopro/ultra/apk;->rememberSource(Ljava/lang/String;)V

    iget v2, p0, Lcom/ibopro/ultra/apk;->cat:I

    iput v2, p0, Lcom/ibopro/ultra/apk;->category:I

    const-string v8, "Abriendo cat\u00e1logo\u2026"

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-class v3, Lcom/ibopro/ultra/MainActivity;

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0, p0, v3}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v3, "source"

    invoke-virtual {v0, v3, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v3, "section"

    invoke-virtual {v0, v3, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;

    iget-object v5, p0, Lcom/ibopro/ultra/apk;->destination:Ljava/lang/String;

    const-string v3, "destination"

    invoke-virtual {v0, v3, v5}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const v5, 0x0

    iput-object v5, p0, Lcom/ibopro/ultra/apk;->destination:Ljava/lang/String;

    const v4, 0x37

    invoke-virtual {p0, v0, v4}, Landroid/app/Activity;->startActivityForResult(Landroid/content/Intent;I)V

    return-void

    :cond_62
    const-string v8, "Selecciona una lista activa."

    iput-object v8, p0, Lcom/ibopro/ultra/apk;->feedback:Ljava/lang/String;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->info:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->status:Landroid/widget/TextView;

    invoke-virtual {v6, v8}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void

    :cond_71
    const v1, 0x1

    if-ne v0, v1, :cond_7c

    iget-object v2, p0, Lcom/ibopro/ultra/apk;->live:Landroid/view/View;

    invoke-virtual {v2}, Landroid/view/View;->performClick()Z

    return-void

    :cond_7c
    const v1, 0x2

    if-ne v0, v1, :cond_87

    iget-object v2, p0, Lcom/ibopro/ultra/apk;->movies:Landroid/view/View;

    invoke-virtual {v2}, Landroid/view/View;->performClick()Z

    return-void

    :cond_87
    const v1, 0x3

    if-ne v0, v1, :cond_92

    iget-object v2, p0, Lcom/ibopro/ultra/apk;->series:Landroid/view/View;

    invoke-virtual {v2}, Landroid/view/View;->performClick()Z

    return-void

    :cond_92
    const v1, 0x4

    if-ne v0, v1, :cond_9d

    iget-object v2, p0, Lcom/ibopro/ultra/apk;->sport:Landroid/view/View;

    invoke-virtual {v2}, Landroid/view/View;->performClick()Z

    return-void

    :cond_9d
    const v1, 0x5

    if-ne v0, v1, :cond_a8

    iget-object v2, p0, Lcom/ibopro/ultra/apk;->lists:Landroid/view/View;

    invoke-virtual {v2}, Landroid/view/View;->performClick()Z

    return-void

    :cond_a8
    const v1, 0x6

    if-ne v0, v1, :cond_b3

    iget-object v2, p0, Lcom/ibopro/ultra/apk;->settings:Landroid/view/View;

    invoke-virtual {v2}, Landroid/view/View;->performClick()Z

    return-void

    :cond_b3
    const v1, 0x7

    if-ne v0, v1, :cond_be

    iget-object v2, p0, Lcom/ibopro/ultra/apk;->refresh:Landroid/view/View;

    invoke-virtual {v2}, Landroid/view/View;->performClick()Z

    return-void

    :cond_be
    const v1, 0x8

    if-ne v0, v1, :cond_c9

    iget-object v2, p0, Lcom/ibopro/ultra/apk;->exit:Landroid/view/View;

    invoke-virtual {v2}, Landroid/view/View;->performClick()Z

    return-void

    :cond_c9
    return-void

    :cond_ca
    iget v0, p0, Lcom/ibopro/ultra/apk;->task:I

    const v1, 0x8

    if-ne v0, v1, :cond_117

    const v0, 0x0

    iput v0, p0, Lcom/ibopro/ultra/apk;->task:I

    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v5

    const-string v6, "android_id"

    invoke-static {v5, v6}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-static {p0, v4}, Lcom/ibopro/ultra/DeviceProfile;->attach(Landroid/content/Context;Lorg/json/JSONObject;)V

    const-string v8, "androidId"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "58"

    const-string v8, "homeVersion"

    invoke-virtual {v4, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->api(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v7

    new-instance v5, Lcom/android/volley/toolbox/JsonObjectRequest;

    invoke-direct {v5, v7, v4, p0, p0}, Lcom/android/volley/toolbox/JsonObjectRequest;-><init>(Ljava/lang/String;Lorg/json/JSONObject;Lcom/android/volley/Response$Listener;Lcom/android/volley/Response$ErrorListener;)V

    const v6, 0x0

    invoke-virtual {v5, v6}, Lcom/android/volley/Request;->setShouldCache(Z)Lcom/android/volley/Request;

    const v4, 0x7530

    const v7, 0x3f800000    # 1.0f

    new-instance v3, Lcom/android/volley/DefaultRetryPolicy;

    invoke-direct {v3, v4, v6, v7}, Lcom/android/volley/DefaultRetryPolicy;-><init>(IIF)V

    invoke-virtual {v5, v3}, Lcom/android/volley/Request;->setRetryPolicy(Lcom/android/volley/RetryPolicy;)Lcom/android/volley/Request;

    iget-object v6, p0, Lcom/ibopro/ultra/apk;->queue:Lcom/android/volley/RequestQueue;

    invoke-virtual {v6, v5}, Lcom/android/volley/RequestQueue;->add(Lcom/android/volley/Request;)Lcom/android/volley/Request;

    return-void

    :cond_117
    iget v0, p0, Lcom/ibopro/ultra/apk;->lite:I

    if-nez v0, :cond_125

    :try_start_11b
    invoke-static {p0}, Lcom/ibopro/ultra/Catalog;->read(Lcom/ibopro/ultra/apk;)V
    :try_end_11e
    .catchall {:try_start_11b .. :try_end_11e} :catchall_11f

    return-void

    :catchall_11f
    move-exception v0

    const v0, 0x1

    iput v0, p0, Lcom/ibopro/ultra/apk;->lite:I

    :cond_125
    invoke-virtual {p0}, Lcom/ibopro/ultra/apk;->readCompat()V

    return-void
.end method

.method public setGames(Ljava/lang/String;)V
    .registers 12
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iput-object p1, p0, Lcom/ibopro/ultra/apk;->agenda:Ljava/lang/String;

    return-void
.end method

.method public showDashboard()V
    .registers 11

    :try_start_0
    iget-object v1, p0, Lcom/ibopro/ultra/apk;->webHome:Landroid/webkit/WebView;

    if-nez v1, :cond_5a

    new-instance v1, Landroid/webkit/WebView;

    invoke-direct {v1, p0}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    const v2, -0xf4f3f1

    invoke-virtual {v1, v2}, Landroid/view/View;->setBackgroundColor(I)V

    invoke-virtual {v1}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v2

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setAllowFileAccess(Z)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setAllowContentAccess(Z)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setAllowFileAccessFromFileURLs(Z)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setAllowUniversalAccessFromFileURLs(Z)V

    const-string v2, "Dashboard"

    invoke-virtual {v1, p0, v2}, Landroid/webkit/WebView;->addJavascriptInterface(Ljava/lang/Object;Ljava/lang/String;)V

    const-string v2, "file:///android_asset/home.html"

    invoke-virtual {v1, v2}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->webHome:Landroid/webkit/WebView;

    iput-object v1, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    iget v2, p0, Lcom/ibopro/ultra/apk;->page:I

    if-nez v2, :cond_5d

    const v0, 0x0

    iput v0, p0, Lcom/ibopro/ultra/apk;->page:I

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    invoke-virtual {p0, v0}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->home:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->requestFocus()Z

    goto/16 :goto_5d

    :cond_5a
    invoke-virtual {v1}, Landroid/webkit/WebView;->reload()V
    :try_end_5d
    .catchall {:try_start_0 .. :try_end_5d} :catchall_5e

    :cond_5d
    :goto_5d
    return-void

    :catchall_5e
    move-exception v0

    return-void
.end method

.method public snapshotText()Ljava/lang/String;
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/ibopro/ultra/apk;->snapshot:Ljava/lang/String;

    return-object v0
.end method

.method public startFeed(I)V
    .registers 12
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    invoke-virtual {p0}, Lcom/ibopro/ultra/apk;->cancelFeed()V

    const v0, 0x0

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->scoreBuffer:Ljava/util/concurrent/ArrayBlockingQueue;

    :try_start_8
    const v1, 0x0

    if-ne v1, p1, :cond_11

    const-string v2, "https://site.api.espn.com/apis/site/v2/sports/soccer/all/scoreboard"

    goto/16 :goto_36

    :cond_11
    const v1, 0x1

    if-ne v1, p1, :cond_1a

    const-string v2, "https://site.api.espn.com/apis/site/v2/sports/basketball/nba/scoreboard"

    goto/16 :goto_36

    :cond_1a
    const v1, 0x2

    if-ne v1, p1, :cond_23

    const-string v2, "https://site.api.espn.com/apis/site/v2/sports/football/nfl/scoreboard"

    goto/16 :goto_36

    :cond_23
    const v1, 0x3

    if-ne v1, p1, :cond_2c

    const-string v2, "https://site.api.espn.com/apis/site/v2/sports/hockey/nhl/scoreboard"

    goto/16 :goto_36

    :cond_2c
    const v1, 0x4

    if-ne v1, p1, :cond_35

    const-string v2, "https://site.api.espn.com/apis/site/v2/sports/baseball/mlb/scoreboard"

    goto/16 :goto_36

    :cond_35
    return-void

    :goto_36
    const v4, 0x4

    new-instance v3, Ljava/util/concurrent/ArrayBlockingQueue;

    invoke-direct {v3, v4}, Ljava/util/concurrent/ArrayBlockingQueue;-><init>(I)V

    new-instance v4, Lcom/ibopro/ultra/Highlights;

    invoke-direct {v4, v2, v2, v3}, Lcom/ibopro/ultra/Highlights;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/util/concurrent/ArrayBlockingQueue;)V

    iput-object v3, p0, Lcom/ibopro/ultra/apk;->scoreBuffer:Ljava/util/concurrent/ArrayBlockingQueue;

    iput-object v4, p0, Lcom/ibopro/ultra/apk;->scoreThread:Lcom/ibopro/ultra/Highlights;

    invoke-virtual {v4}, Ljava/lang/Thread;->start()V
    :try_end_4a
    .catchall {:try_start_8 .. :try_end_4a} :catchall_4b

    return-void

    :catchall_4b
    move-exception v0

    return-void
.end method

.method public startRead(ILjava/lang/String;)V
    .registers 13
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    invoke-virtual {p0}, Lcom/ibopro/ultra/apk;->cancelRead()V

    const v0, 0x0

    iput-object v0, p0, Lcom/ibopro/ultra/apk;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    :try_start_8
    iget-object v0, p0, Lcom/ibopro/ultra/apk;->allowed:Lorg/json/JSONArray;

    if-eqz v0, :cond_2c

    invoke-virtual {v0, p1}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v1

    if-eqz v1, :cond_2c

    const-string v8, "url"

    invoke-virtual {v1, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    const v4, 0x4

    new-instance v3, Ljava/util/concurrent/ArrayBlockingQueue;

    invoke-direct {v3, v4}, Ljava/util/concurrent/ArrayBlockingQueue;-><init>(I)V

    new-instance v4, Lcom/ibopro/ultra/Highlights;

    invoke-direct {v4, v2, p2, v3}, Lcom/ibopro/ultra/Highlights;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/util/concurrent/ArrayBlockingQueue;)V

    iput-object v3, p0, Lcom/ibopro/ultra/apk;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    iput-object v4, p0, Lcom/ibopro/ultra/apk;->fetcher:Lcom/ibopro/ultra/Highlights;

    invoke-virtual {v4}, Ljava/lang/Thread;->start()V
    :try_end_2c
    .catchall {:try_start_8 .. :try_end_2c} :catchall_2d

    :cond_2c
    return-void

    :catchall_2d
    move-exception v0

    return-void
.end method

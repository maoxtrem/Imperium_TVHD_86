.class public Lcom/ibopro/ultra/Pair;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public link:Ljava/lang/String;

.field public owner:Lcom/ibopro/ultra/apk;

.field public passw:Ljava/lang/String;

.field public user:Ljava/lang/String;


# direct methods
.method public constructor <init>(Lcom/ibopro/ultra/apk;)V
    .registers 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/Pair;->owner:Lcom/ibopro/ultra/apk;

    return-void
.end method

.method public static layout(Lcom/ibopro/ultra/apk;Landroid/widget/ScrollView;Landroid/widget/LinearLayout;)V
    .registers 10

    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const/4 v1, 0x0

    const/4 v2, -0x2

    const v3, 0x40000000    # 2.0f

    new-instance v4, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v4, v1, v2, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, p2, v4}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-virtual {p1, v0}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    :try_start_15
    new-instance v5, Landroid/webkit/WebView;

    invoke-direct {v5, p0}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    invoke-virtual {v5, v1}, Landroid/view/View;->setFocusableInTouchMode(Z)V

    invoke-virtual {v5, v1}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v5}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v4

    const/4 v2, 0x1

    invoke-virtual {v4, v2}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    invoke-virtual {v4, v1}, Landroid/webkit/WebSettings;->setAllowFileAccess(Z)V

    new-instance v4, Lcom/ibopro/ultra/Pair;

    invoke-direct {v4, p0}, Lcom/ibopro/ultra/Pair;-><init>(Lcom/ibopro/ultra/apk;)V

    const-string v6, "ImperiumPair"

    invoke-virtual {v5, v4, v6}, Landroid/webkit/WebView;->addJavascriptInterface(Ljava/lang/Object;Ljava/lang/String;)V

    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object v2

    invoke-virtual {v2}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v2

    iget v2, v2, Landroid/util/DisplayMetrics;->heightPixels:I

    mul-int/lit8 v2, v2, 0x9

    div-int/lit8 v2, v2, 0xa

    const v3, 0x3f800000    # 1.0f

    new-instance v4, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v4, v1, v2, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v5, v4}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    iput-object v5, p0, Lcom/ibopro/ultra/apk;->mobile:Landroid/webkit/WebView;
    :try_end_50
    .catch Ljava/lang/Exception; {:try_start_15 .. :try_end_50} :catch_51

    return-void

    :catch_51
    move-exception v0

    return-void
.end method

.method public static style(Landroid/widget/EditText;)V
    .registers 5

    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Landroid/view/View;->setFocusableInTouchMode(Z)V

    invoke-virtual {p0, v0}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {p0, v0}, Landroid/view/View;->setClickable(Z)V

    invoke-virtual {p0, v0}, Landroid/view/View;->setEnabled(Z)V

    invoke-virtual {p0, v0}, Landroid/widget/TextView;->setShowSoftInputOnFocus(Z)V

    new-instance v1, Landroid/graphics/drawable/StateListDrawable;

    invoke-direct {v1}, Landroid/graphics/drawable/StateListDrawable;-><init>()V

    const v0, 0x101009c

    filled-new-array {v0}, [I

    move-result-object v2

    new-instance v3, Landroid/graphics/drawable/ColorDrawable;

    const v0, -0x318e

    invoke-direct {v3, v0}, Landroid/graphics/drawable/ColorDrawable;-><init>(I)V

    invoke-virtual {v1, v2, v3}, Landroid/graphics/drawable/StateListDrawable;->addState([ILandroid/graphics/drawable/Drawable;)V

    const/4 v0, 0x0

    new-array v2, v0, [I

    new-instance v3, Landroid/graphics/drawable/ColorDrawable;

    const v0, -0x70b14

    invoke-direct {v3, v0}, Landroid/graphics/drawable/ColorDrawable;-><init>(I)V

    invoke-virtual {v1, v2, v3}, Landroid/graphics/drawable/StateListDrawable;->addState([ILandroid/graphics/drawable/Drawable;)V

    invoke-virtual {p0, v1}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const/16 v0, 0x12

    const/16 v1, 0xc

    invoke-virtual {p0, v0, v1, v0, v1}, Landroid/view/View;->setPadding(IIII)V

    return-void
.end method


# virtual methods
.method public fill(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .registers 6
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/ibopro/ultra/Pair;->owner:Lcom/ibopro/ultra/apk;

    new-instance v1, Lcom/ibopro/ultra/Pair;

    invoke-direct {v1, v0}, Lcom/ibopro/ultra/Pair;-><init>(Lcom/ibopro/ultra/apk;)V

    iput-object p1, v1, Lcom/ibopro/ultra/Pair;->user:Ljava/lang/String;

    iput-object p2, v1, Lcom/ibopro/ultra/Pair;->passw:Ljava/lang/String;

    iput-object p3, v1, Lcom/ibopro/ultra/Pair;->link:Ljava/lang/String;

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void
.end method

.method public run()V
    .registers 5

    iget-object v0, p0, Lcom/ibopro/ultra/Pair;->owner:Lcom/ibopro/ultra/apk;

    iget-object v1, v0, Lcom/ibopro/ultra/apk;->form:Landroid/widget/ScrollView;

    invoke-virtual {v1}, Landroid/view/View;->isShown()Z

    move-result v1

    if-eqz v1, :cond_36

    iget-object v1, p0, Lcom/ibopro/ultra/Pair;->link:Ljava/lang/String;

    invoke-static {v1}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_23

    iget-object v2, v0, Lcom/ibopro/ultra/apk;->link:Landroid/widget/EditText;

    iget-object v3, v0, Lcom/ibopro/ultra/apk;->manual:Landroid/widget/Button;

    invoke-virtual {v2}, Landroid/view/View;->getVisibility()I

    move-result v0

    if-eqz v0, :cond_1f

    invoke-virtual {v3}, Landroid/view/View;->performClick()Z

    :cond_1f
    invoke-virtual {v2, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    goto :goto_33

    :cond_23
    iget-object v1, p0, Lcom/ibopro/ultra/Pair;->user:Ljava/lang/String;

    iget-object v2, v0, Lcom/ibopro/ultra/apk;->user:Landroid/widget/EditText;

    invoke-virtual {v2, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v1, p0, Lcom/ibopro/ultra/Pair;->passw:Ljava/lang/String;

    iget-object v2, v0, Lcom/ibopro/ultra/apk;->passw:Landroid/widget/EditText;

    invoke-virtual {v2, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v3, v0, Lcom/ibopro/ultra/apk;->submit:Landroid/widget/Button;

    :goto_33
    invoke-virtual {v3}, Landroid/view/View;->requestFocus()Z

    :cond_36
    return-void
.end method

.class Lcom/ibopro/ultra/Server$7;
.super Ljava/lang/Object;
.source "Server.java"

# interfaces
.implements Landroid/view/View$OnKeyListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/ibopro/ultra/Server;->show(Landroid/app/Activity;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field private final synthetic val$a:Landroid/app/Activity;

.field private final synthetic val$field:Landroid/widget/EditText;

.field private final synthetic val$go:Landroid/widget/Button;


# direct methods
.method constructor <init>(Landroid/widget/Button;Landroid/app/Activity;Landroid/widget/EditText;)V
    .registers 4

    .line 76
    iput-object p1, p0, Lcom/ibopro/ultra/Server$7;->val$go:Landroid/widget/Button;

    iput-object p2, p0, Lcom/ibopro/ultra/Server$7;->val$a:Landroid/app/Activity;

    iput-object p3, p0, Lcom/ibopro/ultra/Server$7;->val$field:Landroid/widget/EditText;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onKey(Landroid/view/View;ILandroid/view/KeyEvent;)Z
    .registers 6

    .line 77
    const/4 p1, 0x1

    const/16 v0, 0x14

    if-ne p2, v0, :cond_11

    invoke-virtual {p3}, Landroid/view/KeyEvent;->getAction()I

    move-result p2

    if-nez p2, :cond_10

    iget-object p2, p0, Lcom/ibopro/ultra/Server$7;->val$go:Landroid/widget/Button;

    invoke-virtual {p2}, Landroid/widget/Button;->requestFocus()Z

    :cond_10
    return p1

    .line 78
    :cond_11
    const/16 v0, 0x17

    const/4 v1, 0x0

    if-eq p2, v0, :cond_1c

    const/16 v0, 0x42

    if-ne p2, v0, :cond_1b

    goto :goto_1c

    :cond_1b
    return v1

    :cond_1c
    :goto_1c
    invoke-virtual {p3}, Landroid/view/KeyEvent;->getAction()I

    move-result p2

    if-ne p2, p1, :cond_31

    iget-object p2, p0, Lcom/ibopro/ultra/Server$7;->val$a:Landroid/app/Activity;

    const-string p3, "input_method"

    invoke-virtual {p2, p3}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Landroid/view/inputmethod/InputMethodManager;

    iget-object p3, p0, Lcom/ibopro/ultra/Server$7;->val$field:Landroid/widget/EditText;

    invoke-virtual {p2, p3, v1}, Landroid/view/inputmethod/InputMethodManager;->showSoftInput(Landroid/view/View;I)Z

    :cond_31
    return p1
.end method

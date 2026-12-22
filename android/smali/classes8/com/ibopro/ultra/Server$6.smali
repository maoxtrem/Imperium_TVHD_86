.class Lcom/ibopro/ultra/Server$6;
.super Ljava/lang/Object;
.source "Server.java"

# interfaces
.implements Landroid/widget/TextView$OnEditorActionListener;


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
.method constructor <init>(Landroid/app/Activity;Landroid/widget/EditText;Landroid/widget/Button;)V
    .registers 4

    .line 73
    iput-object p1, p0, Lcom/ibopro/ultra/Server$6;->val$a:Landroid/app/Activity;

    iput-object p2, p0, Lcom/ibopro/ultra/Server$6;->val$field:Landroid/widget/EditText;

    iput-object p3, p0, Lcom/ibopro/ultra/Server$6;->val$go:Landroid/widget/Button;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onEditorAction(Landroid/widget/TextView;ILandroid/view/KeyEvent;)Z
    .registers 4

    .line 74
    const/4 p1, 0x0

    const/4 p3, 0x6

    if-eq p2, p3, :cond_5

    return p1

    :cond_5
    iget-object p2, p0, Lcom/ibopro/ultra/Server$6;->val$a:Landroid/app/Activity;

    const-string p3, "input_method"

    invoke-virtual {p2, p3}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Landroid/view/inputmethod/InputMethodManager;

    iget-object p3, p0, Lcom/ibopro/ultra/Server$6;->val$field:Landroid/widget/EditText;

    invoke-virtual {p3}, Landroid/widget/EditText;->getWindowToken()Landroid/os/IBinder;

    move-result-object p3

    invoke-virtual {p2, p3, p1}, Landroid/view/inputmethod/InputMethodManager;->hideSoftInputFromWindow(Landroid/os/IBinder;I)Z

    iget-object p1, p0, Lcom/ibopro/ultra/Server$6;->val$go:Landroid/widget/Button;

    invoke-virtual {p1}, Landroid/widget/Button;->requestFocus()Z

    const/4 p1, 0x1

    return p1
.end method

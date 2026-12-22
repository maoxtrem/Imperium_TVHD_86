.class Lcom/ibopro/ultra/Server$5;
.super Ljava/lang/Object;
.source "Server.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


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

.field private final synthetic val$dialog:Landroid/app/Dialog;

.field private final synthetic val$field:Landroid/widget/EditText;

.field private final synthetic val$msg:Landroid/widget/TextView;


# direct methods
.method constructor <init>(Landroid/widget/EditText;Landroid/widget/TextView;Landroid/app/Activity;Landroid/app/Dialog;)V
    .registers 5

    .line 67
    iput-object p1, p0, Lcom/ibopro/ultra/Server$5;->val$field:Landroid/widget/EditText;

    iput-object p2, p0, Lcom/ibopro/ultra/Server$5;->val$msg:Landroid/widget/TextView;

    iput-object p3, p0, Lcom/ibopro/ultra/Server$5;->val$a:Landroid/app/Activity;

    iput-object p4, p0, Lcom/ibopro/ultra/Server$5;->val$dialog:Landroid/app/Dialog;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .registers 4

    .line 68
    iget-object p1, p0, Lcom/ibopro/ultra/Server$5;->val$field:Landroid/widget/EditText;

    invoke-virtual {p1}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lcom/ibopro/ultra/Server;->normalize(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 69
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    if-nez v0, :cond_21

    iget-object p1, p0, Lcom/ibopro/ultra/Server$5;->val$msg:Landroid/widget/TextView;

    const-string v0, "Revisa el dominio. Ejemplo: https://panel.tudominio.com"

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object p1, p0, Lcom/ibopro/ultra/Server$5;->val$field:Landroid/widget/EditText;

    invoke-virtual {p1}, Landroid/widget/EditText;->requestFocus()Z

    return-void

    .line 70
    :cond_21
    iget-object v0, p0, Lcom/ibopro/ultra/Server$5;->val$a:Landroid/app/Activity;

    invoke-static {v0}, Lcom/ibopro/ultra/Server;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "origin"

    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result p1

    if-nez p1, :cond_3f

    iget-object p1, p0, Lcom/ibopro/ultra/Server$5;->val$msg:Landroid/widget/TextView;

    const-string v0, "No se pudo guardar. Intenta de nuevo."

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void

    .line 71
    :cond_3f
    iget-object p1, p0, Lcom/ibopro/ultra/Server$5;->val$dialog:Landroid/app/Dialog;

    invoke-virtual {p1}, Landroid/app/Dialog;->dismiss()V

    iget-object p1, p0, Lcom/ibopro/ultra/Server$5;->val$a:Landroid/app/Activity;

    invoke-virtual {p1}, Landroid/app/Activity;->recreate()V

    .line 72
    return-void
.end method

.class public final synthetic Lcom/ibopro/ultra/App$$ExternalSyntheticLambda12;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroid/widget/TextView$OnEditorActionListener;


# instance fields
.field public final synthetic f$0:Lcom/ibopro/ultra/App;


# direct methods
.method public synthetic constructor <init>(Lcom/ibopro/ultra/App;)V
    .registers 2

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda12;->f$0:Lcom/ibopro/ultra/App;

    return-void
.end method


# virtual methods
.method public final onEditorAction(Landroid/widget/TextView;ILandroid/view/KeyEvent;)Z
    .registers 5

    .line 0
    iget-object v0, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda12;->f$0:Lcom/ibopro/ultra/App;

    invoke-virtual {v0, p1, p2, p3}, Lcom/ibopro/ultra/App;->lambda$0$com-ibopro-ultra-App(Landroid/widget/TextView;ILandroid/view/KeyEvent;)Z

    move-result p1

    return p1
.end method

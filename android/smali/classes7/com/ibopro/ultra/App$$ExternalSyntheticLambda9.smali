.class public final synthetic Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroid/content/DialogInterface$OnKeyListener;


# instance fields
.field public final synthetic f$0:Landroid/app/Dialog;

.field public final synthetic f$1:Landroid/widget/VideoView;

.field public final synthetic f$2:[I

.field public final synthetic f$3:Ljava/util/ArrayList;

.field public final synthetic f$4:Ljava/lang/Runnable;


# direct methods
.method public synthetic constructor <init>(Landroid/app/Dialog;Landroid/widget/VideoView;[ILjava/util/ArrayList;Ljava/lang/Runnable;)V
    .registers 6

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;->f$0:Landroid/app/Dialog;

    iput-object p2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;->f$1:Landroid/widget/VideoView;

    iput-object p3, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;->f$2:[I

    iput-object p4, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;->f$3:Ljava/util/ArrayList;

    iput-object p5, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;->f$4:Ljava/lang/Runnable;

    return-void
.end method


# virtual methods
.method public final onKey(Landroid/content/DialogInterface;ILandroid/view/KeyEvent;)Z
    .registers 12

    .line 0
    iget-object v0, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;->f$0:Landroid/app/Dialog;

    iget-object v1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;->f$1:Landroid/widget/VideoView;

    iget-object v2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;->f$2:[I

    iget-object v3, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;->f$3:Ljava/util/ArrayList;

    iget-object v4, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda9;->f$4:Ljava/lang/Runnable;

    move-object v5, p1

    move v6, p2

    move-object v7, p3

    invoke-static/range {v0 .. v7}, Lcom/ibopro/ultra/App;->lambda$13(Landroid/app/Dialog;Landroid/widget/VideoView;[ILjava/util/ArrayList;Ljava/lang/Runnable;Landroid/content/DialogInterface;ILandroid/view/KeyEvent;)Z

    move-result p1

    return p1
.end method

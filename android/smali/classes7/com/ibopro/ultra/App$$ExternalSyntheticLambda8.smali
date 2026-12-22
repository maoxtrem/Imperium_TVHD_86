.class public final synthetic Lcom/ibopro/ultra/App$$ExternalSyntheticLambda8;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroid/content/DialogInterface$OnDismissListener;


# instance fields
.field public final synthetic f$0:Landroid/widget/VideoView;

.field public final synthetic f$1:Landroid/widget/ListView;

.field public final synthetic f$2:[I


# direct methods
.method public synthetic constructor <init>(Landroid/widget/VideoView;Landroid/widget/ListView;[I)V
    .registers 4

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda8;->f$0:Landroid/widget/VideoView;

    iput-object p2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda8;->f$1:Landroid/widget/ListView;

    iput-object p3, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda8;->f$2:[I

    return-void
.end method


# virtual methods
.method public final onDismiss(Landroid/content/DialogInterface;)V
    .registers 5

    .line 0
    iget-object v0, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda8;->f$0:Landroid/widget/VideoView;

    iget-object v1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda8;->f$1:Landroid/widget/ListView;

    iget-object v2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda8;->f$2:[I

    invoke-static {v0, v1, v2, p1}, Lcom/ibopro/ultra/App;->lambda$12(Landroid/widget/VideoView;Landroid/widget/ListView;[ILandroid/content/DialogInterface;)V

    return-void
.end method

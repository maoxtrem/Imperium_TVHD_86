.class public final synthetic Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lcom/ibopro/ultra/App;

.field public final synthetic f$1:Ljava/util/ArrayList;

.field public final synthetic f$2:[I

.field public final synthetic f$3:Landroid/widget/ListView;

.field public final synthetic f$4:Landroid/widget/VideoView;


# direct methods
.method public synthetic constructor <init>(Lcom/ibopro/ultra/App;Ljava/util/ArrayList;[ILandroid/widget/ListView;Landroid/widget/VideoView;)V
    .registers 6

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;->f$0:Lcom/ibopro/ultra/App;

    iput-object p2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;->f$1:Ljava/util/ArrayList;

    iput-object p3, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;->f$2:[I

    iput-object p4, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;->f$3:Landroid/widget/ListView;

    iput-object p5, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;->f$4:Landroid/widget/VideoView;

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 6

    .line 0
    iget-object v0, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;->f$0:Lcom/ibopro/ultra/App;

    iget-object v1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;->f$1:Ljava/util/ArrayList;

    iget-object v2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;->f$2:[I

    iget-object v3, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;->f$3:Landroid/widget/ListView;

    iget-object v4, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda5;->f$4:Landroid/widget/VideoView;

    invoke-virtual {v0, v1, v2, v3, v4}, Lcom/ibopro/ultra/App;->lambda$9$com-ibopro-ultra-App(Ljava/util/ArrayList;[ILandroid/widget/ListView;Landroid/widget/VideoView;)V

    return-void
.end method

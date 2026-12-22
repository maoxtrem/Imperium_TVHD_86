.class public final synthetic Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lcom/ibopro/ultra/App;

.field public final synthetic f$1:I

.field public final synthetic f$2:Ljava/util/ArrayList;

.field public final synthetic f$3:I

.field public final synthetic f$4:Z

.field public final synthetic f$5:Ljava/lang/String;


# direct methods
.method public synthetic constructor <init>(Lcom/ibopro/ultra/App;ILjava/util/ArrayList;IZLjava/lang/String;)V
    .registers 7

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$0:Lcom/ibopro/ultra/App;

    iput p2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$1:I

    iput-object p3, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$2:Ljava/util/ArrayList;

    iput p4, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$3:I

    iput-boolean p5, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$4:Z

    iput-object p6, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$5:Ljava/lang/String;

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 7

    .line 0
    iget-object v0, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$0:Lcom/ibopro/ultra/App;

    iget v1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$1:I

    iget-object v2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$2:Ljava/util/ArrayList;

    iget v3, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$3:I

    iget-boolean v4, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$4:Z

    iget-object v5, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda2;->f$5:Ljava/lang/String;

    invoke-virtual/range {v0 .. v5}, Lcom/ibopro/ultra/App;->lambda$6$com-ibopro-ultra-App(ILjava/util/ArrayList;IZLjava/lang/String;)V

    return-void
.end method

.class public final synthetic Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lcom/ibopro/ultra/App;

.field public final synthetic f$1:Ljava/lang/String;

.field public final synthetic f$2:I

.field public final synthetic f$3:I

.field public final synthetic f$4:Z


# direct methods
.method public synthetic constructor <init>(Lcom/ibopro/ultra/App;Ljava/lang/String;IIZ)V
    .registers 6

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;->f$0:Lcom/ibopro/ultra/App;

    iput-object p2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;->f$1:Ljava/lang/String;

    iput p3, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;->f$2:I

    iput p4, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;->f$3:I

    iput-boolean p5, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;->f$4:Z

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 6

    .line 0
    iget-object v0, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;->f$0:Lcom/ibopro/ultra/App;

    iget-object v1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;->f$1:Ljava/lang/String;

    iget v2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;->f$2:I

    iget v3, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;->f$3:I

    iget-boolean v4, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda13;->f$4:Z

    invoke-virtual {v0, v1, v2, v3, v4}, Lcom/ibopro/ultra/App;->lambda$5$com-ibopro-ultra-App(Ljava/lang/String;IIZ)V

    return-void
.end method

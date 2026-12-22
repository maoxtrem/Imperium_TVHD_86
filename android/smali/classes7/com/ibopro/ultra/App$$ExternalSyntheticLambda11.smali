.class public final synthetic Lcom/ibopro/ultra/App$$ExternalSyntheticLambda11;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroid/widget/AdapterView$OnItemClickListener;


# instance fields
.field public final synthetic f$0:Lcom/ibopro/ultra/App;

.field public final synthetic f$1:Ljava/util/ArrayList;

.field public final synthetic f$2:Landroid/widget/ListView;


# direct methods
.method public synthetic constructor <init>(Lcom/ibopro/ultra/App;Ljava/util/ArrayList;Landroid/widget/ListView;)V
    .registers 4

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda11;->f$0:Lcom/ibopro/ultra/App;

    iput-object p2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda11;->f$1:Ljava/util/ArrayList;

    iput-object p3, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda11;->f$2:Landroid/widget/ListView;

    return-void
.end method


# virtual methods
.method public final onItemClick(Landroid/widget/AdapterView;Landroid/view/View;IJ)V
    .registers 14

    .line 0
    iget-object v0, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda11;->f$0:Lcom/ibopro/ultra/App;

    iget-object v1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda11;->f$1:Ljava/util/ArrayList;

    iget-object v2, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda11;->f$2:Landroid/widget/ListView;

    move-object v3, p1

    move-object v4, p2

    move v5, p3

    move-wide v6, p4

    invoke-virtual/range {v0 .. v7}, Lcom/ibopro/ultra/App;->lambda$8$com-ibopro-ultra-App(Ljava/util/ArrayList;Landroid/widget/ListView;Landroid/widget/AdapterView;Landroid/view/View;IJ)V

    return-void
.end method

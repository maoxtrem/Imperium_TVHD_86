.class public final Lcom/ibopro/ultra/ServicePicker;
.super Ljava/lang/Object;
.implements Landroid/content/DialogInterface$OnClickListener;

.field private owner:Lcom/ibopro/ultra/apk;
.field private choices:Lorg/json/JSONArray;

.method private constructor <init>(Lcom/ibopro/ultra/apk;Lorg/json/JSONArray;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/ibopro/ultra/ServicePicker;->owner:Lcom/ibopro/ultra/apk;
    iput-object p2, p0, Lcom/ibopro/ultra/ServicePicker;->choices:Lorg/json/JSONArray;
    return-void
.end method

.method public static show(Lcom/ibopro/ultra/apk;Lorg/json/JSONObject;)Z
    .locals 7
    const-string v0, "choices"
    invoke-virtual {p1,v0}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;
    move-result-object v0
    if-eqz v0, :skip
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I
    move-result v1
    const/4 v2, 0x2
    if-lt v1,v2,:skip
    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z
    move-result v2
    if-nez v2,:skip
    new-array v2,v1,[Ljava/lang/CharSequence;
    const/4 v3,0x0
    :loop
    invoke-virtual {v0,v3}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;
    move-result-object v4
    if-eqz v4,:skip
    const-string v5,"name"
    invoke-virtual {v4,v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v4
    aput-object v4,v2,v3
    add-int/lit8 v3,v3,0x1
    if-lt v3,v1,:loop
    new-instance v4,Lcom/ibopro/ultra/ServicePicker;
    invoke-direct {v4,p0,v0}, Lcom/ibopro/ultra/ServicePicker;-><init>(Lcom/ibopro/ultra/apk;Lorg/json/JSONArray;)V
    new-instance v5,Landroid/app/AlertDialog$Builder;
    invoke-direct {v5,p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V
    const-string v6,"Selecciona tu servicio"
    invoke-virtual {v5,v6}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;
    invoke-virtual {v5,v2,v4}, Landroid/app/AlertDialog$Builder;->setItems([Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;
    invoke-virtual {v5}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;
    const/4 v0,0x1
    return v0
    :skip
    const/4 v0,0x0
    return v0
.end method

.method public onClick(Landroid/content/DialogInterface;I)V
    .locals 3
    iget-object v0,p0,Lcom/ibopro/ultra/ServicePicker;->owner:Lcom/ibopro/ultra/apk;
    iget-object v1,p0,Lcom/ibopro/ultra/ServicePicker;->choices:Lorg/json/JSONArray;
    invoke-virtual {v1,p2}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;
    move-result-object v1
    if-eqz v1,:end
    const-string v2,"id"
    invoke-virtual {v1,v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    iput-object v1,v0,Lcom/ibopro/ultra/apk;->selection:Ljava/lang/String;
    iget-object v1,v0,Lcom/ibopro/ultra/apk;->submit:Landroid/widget/Button;
    invoke-virtual {v0,v1}, Lcom/ibopro/ultra/apk;->onClick(Landroid/view/View;)V
    const/4 v1,0x0
    iput-object v1,v0,Lcom/ibopro/ultra/apk;->selection:Ljava/lang/String;
    :end
    return-void
.end method

.class public final Lcom/ibopro/ultra/DeviceProfile;
.super Ljava/lang/Object;

.method public static detect(Landroid/content/Context;)Ljava/lang/String;
 .locals 4
 invoke-virtual {p0},Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;
 move-result-object v0
 const-string v1,"amazon.hardware.fire_tv"
 invoke-virtual {v0,v1},Landroid/content/pm/PackageManager;->hasSystemFeature(Ljava/lang/String;)Z
 move-result v1
 if-nez v1,:fire
 sget-object v1,Landroid/os/Build;->MODEL:Ljava/lang/String;
 if-eqz v1,:check
 const-string v2,"AFT"
 invoke-virtual {v1,v2},Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
 move-result v1
 if-eqz v1,:check
 sget-object v1,Landroid/os/Build;->MANUFACTURER:Ljava/lang/String;
 const-string v2,"Amazon"
 invoke-virtual {v2,v1},Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
 move-result v1
 if-nez v1,:fire
 :check
 invoke-virtual {p0},Landroid/content/Context;->getResources()Landroid/content/res/Resources;
 move-result-object v1
 invoke-virtual {v1},Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;
 move-result-object v1
 iget v2,v1,Landroid/content/res/Configuration;->uiMode:I
 and-int/lit8 v2,v2,0xf
 const/4 v3,4
 if-eq v2,v3,:tv
 const-string v2,"android.software.leanback"
 invoke-virtual {v0,v2},Landroid/content/pm/PackageManager;->hasSystemFeature(Ljava/lang/String;)Z
 move-result v2
 if-nez v2,:tv
 const-string v2,"android.hardware.type.television"
 invoke-virtual {v0,v2},Landroid/content/pm/PackageManager;->hasSystemFeature(Ljava/lang/String;)Z
 move-result v2
 if-nez v2,:tv
 const-string v2,"android.hardware.touchscreen"
 invoke-virtual {v0,v2},Landroid/content/pm/PackageManager;->hasSystemFeature(Ljava/lang/String;)Z
 move-result v2
 if-eqz v2,:tv
 iget v2,v1,Landroid/content/res/Configuration;->smallestScreenWidthDp:I
 const/16 v3,600
 if-ge v2,v3,:tablet
 const-string v0,"phone"
 return-object v0
 :tablet
 const-string v0,"tablet"
 return-object v0
 :tv
 const-string v0,"android_tv"
 return-object v0
 :fire
 const-string v0,"fire_tv"
 return-object v0
.end method

.method public static attach(Landroid/content/Context;Lorg/json/JSONObject;)V
 .locals 2
 invoke-static {p0},Lcom/ibopro/ultra/DeviceProfile;->detect(Landroid/content/Context;)Ljava/lang/String;
 move-result-object v0
 const-string v1,"deviceType"
 invoke-virtual {p1,v1,v0},Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
 return-void
.end method

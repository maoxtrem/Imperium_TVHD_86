.class public final Lcom/ibopro/ultra/Updates;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;
.implements Landroid/content/DialogInterface$OnClickListener;

.field private static busy:Z
.field private static prompted:Z
.field private a:Landroid/app/Activity;
.field private url:Ljava/lang/String;
.field private mode:I
.field private installed:I
.field private required:I
.field private remoteName:Ljava/lang/String;
.field private remote:I
.field private file:Ljava/io/File;
.field private progress:Landroid/app/ProgressDialog;

.method public static auto(Landroid/app/Activity;)V
 .locals 1
 sget-boolean v0, Lcom/ibopro/ultra/Updates;->prompted:Z
 if-nez v0, :done
 const/4 v0, 0
 invoke-static {p0,v0}, Lcom/ibopro/ultra/Updates;->start(Landroid/app/Activity;I)V
 :done
 return-void
.end method

.method public static manual(Landroid/app/Activity;)V
 .locals 1
 const/4 v0, 1
 invoke-static {p0,v0}, Lcom/ibopro/ultra/Updates;->start(Landroid/app/Activity;I)V
 return-void
.end method

.method private static start(Landroid/app/Activity;I)V
 .locals 2
 sget-boolean v0, Lcom/ibopro/ultra/Updates;->busy:Z
 if-eqz v0, :go
 if-eqz p1, :end
 const-string v0, "Ya hay una comprobación o descarga en curso."
 invoke-static {p0,v0}, Lcom/ibopro/ultra/Updates;->toast(Landroid/app/Activity;Ljava/lang/String;)V
 return-void
 :go
 if-eqz p1, :create
 const-string v0, "Buscando actualizaciones…"
 invoke-static {p0,v0}, Lcom/ibopro/ultra/Updates;->toast(Landroid/app/Activity;Ljava/lang/String;)V
 :create
 new-instance v0, Lcom/ibopro/ultra/Updates;
 invoke-direct {v0}, Lcom/ibopro/ultra/Updates;-><init>()V
 iput-object p0,v0,Lcom/ibopro/ultra/Updates;->a:Landroid/app/Activity;
 iput p1,v0,Lcom/ibopro/ultra/Updates;->mode:I
 invoke-static {p0}, Lcom/ibopro/ultra/Server;->root(Landroid/content/Context;)Ljava/lang/String;
 move-result-object v1
 const-string p0, "/vs_vps.apk"
 invoke-virtual {v1,p0}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
 move-result-object v1
 iput-object v1,v0,Lcom/ibopro/ultra/Updates;->url:Ljava/lang/String;
 invoke-direct {v0}, Lcom/ibopro/ultra/Updates;->launch()V
 :end
 return-void
.end method

.method private constructor <init>()V
 .locals 0
 invoke-direct {p0}, Ljava/lang/Object;-><init>()V
 return-void
.end method

.method private launch()V
 .locals 1
 const/4 v0,1
 sput-boolean v0,Lcom/ibopro/ultra/Updates;->busy:Z
 new-instance v0,Ljava/lang/Thread;
 invoke-direct {v0,p0},Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
 invoke-virtual {v0},Ljava/lang/Thread;->start()V
 return-void
.end method

.method private static toast(Landroid/app/Activity;Ljava/lang/String;)V
 .locals 1
 const/4 v0,1
 invoke-static {p0,p1,v0},Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;
 move-result-object v0
 invoke-virtual {v0},Landroid/widget/Toast;->show()V
 return-void
.end method

.method public run()V
 .locals 7
 invoke-static {},Landroid/os/Looper;->myLooper()Landroid/os/Looper;
 move-result-object v0
 invoke-static {},Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
 move-result-object v1
 if-ne v0,v1,:work
 invoke-direct {p0},Lcom/ibopro/ultra/Updates;->finishTask()V
 return-void
 :work
 iget-object v6,p0,Lcom/ibopro/ultra/Updates;->a:Landroid/app/Activity;
 const/4 v5,0
 :try_start
 invoke-virtual {v6},Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;
 move-result-object v0
 invoke-virtual {v6},Landroid/content/Context;->getPackageName()Ljava/lang/String;
 move-result-object v1
 const/16 v2,64
 invoke-virtual {v0,v1,v2},Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;
 move-result-object v3
 iget v1,v3,Landroid/content/pm/PackageInfo;->versionCode:I
 iput v1,p0,Lcom/ibopro/ultra/Updates;->installed:I
 invoke-static {v6,v0,v3},Lcom/ibopro/ultra/Updates;->clean(Landroid/content/Context;Landroid/content/pm/PackageManager;Landroid/content/pm/PackageInfo;)V
 new-instance v1,Ljava/net/URL;
 iget-object v2,p0,Lcom/ibopro/ultra/Updates;->url:Ljava/lang/String;
 invoke-direct {v1,v2},Ljava/net/URL;-><init>(Ljava/lang/String;)V
 invoke-virtual {v1},Ljava/net/URL;->openConnection()Ljava/net/URLConnection;
 move-result-object v4
 check-cast v4,Ljavax/net/ssl/HttpsURLConnection;
 move-object v5,v4
 const/4 v1,0
 invoke-virtual {v5,v1},Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V
 invoke-virtual {v5,v1},Ljava/net/URLConnection;->setUseCaches(Z)V
 const/16 v1,8000
 invoke-virtual {v5,v1},Ljava/net/URLConnection;->setConnectTimeout(I)V
 const/16 v1,15000
 invoke-virtual {v5,v1},Ljava/net/URLConnection;->setReadTimeout(I)V
 iget v1,p0,Lcom/ibopro/ultra/Updates;->mode:I
 const/4 v2,2
 if-eq v1,v2,:connect
 const-string v4,"HEAD"
 invoke-virtual {v5,v4},Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V
 :connect
 invoke-virtual {v5},Ljava/net/HttpURLConnection;->getResponseCode()I
 move-result v4
 const/16 v0,200
 if-ne v4,v0,:bad
 if-eq v1,v2,:download
 const-string v1,"X-Imperium-Version-Code"
 const/4 v2,0
 invoke-virtual {v5,v1,v2},Ljava/net/URLConnection;->getHeaderFieldInt(Ljava/lang/String;I)I
 move-result v1
 iput v1,p0,Lcom/ibopro/ultra/Updates;->remote:I
 const-string v1,"X-Imperium-Version-Name"
 invoke-virtual {v5,v1},Ljava/net/URLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;
 move-result-object v1
 iput-object v1,p0,Lcom/ibopro/ultra/Updates;->remoteName:Ljava/lang/String;
 const-string v1,"X-Imperium-Required"
 const/4 v2,0
 invoke-virtual {v5,v1,v2},Ljava/net/URLConnection;->getHeaderFieldInt(Ljava/lang/String;I)I
 move-result v1
 iput v1,p0,Lcom/ibopro/ultra/Updates;->required:I
 goto :close
 :download
 invoke-direct {p0,v5,v3},Lcom/ibopro/ultra/Updates;->download(Ljava/net/HttpURLConnection;Landroid/content/pm/PackageInfo;)V
 :try_end
 .catch Ljava/lang/Exception; {:try_start .. :try_end} :exception
 goto :close
 :exception
 move-exception v0
 :bad
 const/4 v0,0
 iput v0,p0,Lcom/ibopro/ultra/Updates;->remote:I
 :close
 if-eqz v5,:send
 invoke-virtual {v5},Ljava/net/HttpURLConnection;->disconnect()V
 :send
 invoke-virtual {v6,p0},Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
 return-void
.end method

.method private download(Ljava/net/HttpURLConnection;Landroid/content/pm/PackageInfo;)V
 .locals 9
 iget-object v0,p0,Lcom/ibopro/ultra/Updates;->a:Landroid/app/Activity;
 invoke-virtual {v0},Landroid/content/Context;->getCacheDir()Ljava/io/File;
 move-result-object v1
 if-eqz v1,:bad
 new-instance v4,Ljava/io/File;
 const-string v3,"updates"
 invoke-direct {v4,v1,v3},Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
 invoke-virtual {v4},Ljava/io/File;->mkdirs()Z
 move-object v1,v4
 new-instance v2,Ljava/io/File;
 const-string v3,"Imperium-update.apk"
 invoke-direct {v2,v1,v3},Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
 invoke-virtual {p1},Ljava/net/URLConnection;->getInputStream()Ljava/io/InputStream;
 move-result-object v1
 new-instance v3,Ljava/io/FileOutputStream;
 invoke-direct {v3,v2},Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
 :begin
 const/16 v4,16384
 new-array v4,v4,[B
 const/4 v5,0
 const/4 v6,0
 const v7,0x6400000
 :read
 invoke-virtual {v1,v4},Ljava/io/InputStream;->read([B)I
 move-result v8
 if-ltz v8,:done
 add-int/2addr v5,v8
 if-gt v5,v7,:limit
 invoke-virtual {v3,v4,v6,v8},Ljava/io/FileOutputStream;->write([BII)V
 goto :read
 :limit
 new-instance v4,Ljava/io/IOException;
 invoke-direct {v4},Ljava/io/IOException;-><init>()V
 throw v4
 :end
 .catchall {:begin .. :end} :cleanup
 :cleanup
 move-exception v4
 invoke-virtual {v3},Ljava/io/FileOutputStream;->close()V
 invoke-virtual {v1},Ljava/io/InputStream;->close()V
 invoke-virtual {v2},Ljava/io/File;->delete()Z
 throw v4
 :done
 invoke-virtual {v3},Ljava/io/FileOutputStream;->close()V
 invoke-virtual {v1},Ljava/io/InputStream;->close()V
 invoke-virtual {v0},Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;
 move-result-object v0
 invoke-virtual {v2},Ljava/io/File;->getAbsolutePath()Ljava/lang/String;
 move-result-object v1
 const/16 v3,64
 invoke-virtual {v0,v1,v3},Landroid/content/pm/PackageManager;->getPackageArchiveInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;
 move-result-object v0
 if-eqz v0,:invalid
 iget-object v1,p2,Landroid/content/pm/PackageInfo;->packageName:Ljava/lang/String;
 iget-object v3,v0,Landroid/content/pm/PackageInfo;->packageName:Ljava/lang/String;
 invoke-virtual {v1,v3},Ljava/lang/String;->equals(Ljava/lang/Object;)Z
 move-result v1
 if-eqz v1,:invalid
 iget v1,v0,Landroid/content/pm/PackageInfo;->versionCode:I
 iget v3,p2,Landroid/content/pm/PackageInfo;->versionCode:I
 if-le v1,v3,:invalid
 iget v3,p0,Lcom/ibopro/ultra/Updates;->remote:I
 if-ne v1,v3,:invalid
 iget-object v1,p2,Landroid/content/pm/PackageInfo;->signatures:[Landroid/content/pm/Signature;
 iget-object v3,v0,Landroid/content/pm/PackageInfo;->signatures:[Landroid/content/pm/Signature;
 if-eqz v1,:invalid
 array-length v4,v1
 if-eqz v4,:invalid
 invoke-static {v1,v3},Ljava/util/Arrays;->equals([Ljava/lang/Object;[Ljava/lang/Object;)Z
 move-result v4
 if-eqz v4,:invalid
 iput-object v2,p0,Lcom/ibopro/ultra/Updates;->file:Ljava/io/File;
 return-void
 :invalid
 invoke-virtual {v2},Ljava/io/File;->delete()Z
 :bad
 new-instance v0,Ljava/io/IOException;
 invoke-direct {v0},Ljava/io/IOException;-><init>()V
 throw v0
.end method

.method public onClick(Landroid/content/DialogInterface;I)V
 .locals 4
 const/4 v0,-0x2
 if-ne p2,v0,:accept
 invoke-direct {p0},Lcom/ibopro/ultra/Updates;->exitRequired()V
 return-void
 :accept
 sget-boolean v0,Lcom/ibopro/ultra/Updates;->busy:Z
 if-nez v0,:done
 const/4 v0,2
 iput v0,p0,Lcom/ibopro/ultra/Updates;->mode:I
 iget-object v0,p0,Lcom/ibopro/ultra/Updates;->a:Landroid/app/Activity;
 const-string v1,"Imperium TVHD"
 const-string v2,"Descargando y verificando la actualización…"
 const/4 v3,1
 invoke-static {v0,v1,v2,v3},Landroid/app/ProgressDialog;->show(Landroid/content/Context;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Z)Landroid/app/ProgressDialog;
 move-result-object v1
 iput-object v1,p0,Lcom/ibopro/ultra/Updates;->progress:Landroid/app/ProgressDialog;
 invoke-direct {p0},Lcom/ibopro/ultra/Updates;->launch()V
 :done
 return-void
.end method

.method private finishTask()V
 .locals 7
 const/4 v0,0
 sput-boolean v0,Lcom/ibopro/ultra/Updates;->busy:Z
 iget-object v0,p0,Lcom/ibopro/ultra/Updates;->a:Landroid/app/Activity;
 invoke-virtual {v0},Landroid/app/Activity;->isFinishing()Z
 move-result v1
 if-nez v1,:done
 invoke-virtual {v0},Landroid/app/Activity;->isDestroyed()Z
 move-result v1
 if-nez v1,:done
 iget v1,p0,Lcom/ibopro/ultra/Updates;->mode:I
 iget v2,p0,Lcom/ibopro/ultra/Updates;->remote:I
 const/4 v3,2
 if-ne v1,v3,:check
 iget-object v1,p0,Lcom/ibopro/ultra/Updates;->progress:Landroid/app/ProgressDialog;
 invoke-virtual {v1},Landroid/app/Dialog;->dismiss()V
 iget-object v1,p0,Lcom/ibopro/ultra/Updates;->file:Ljava/io/File;
 if-nez v1,:install
 const-string v1,"No se pudo descargar o verificar la actualización. La versión instalada sigue intacta."
 invoke-direct {p0},Lcom/ibopro/ultra/Updates;->exitRequired()V
 invoke-static {v0,v1},Lcom/ibopro/ultra/Updates;->toast(Landroid/app/Activity;Ljava/lang/String;)V
 return-void
 :install
 :try_start
 const-string v2,"com.ibopro.ultra.provider"
 invoke-static {v0,v2,v1},Landroidx/core/content/FileProvider;->getUriForFile(Landroid/content/Context;Ljava/lang/String;Ljava/io/File;)Landroid/net/Uri;
 move-result-object v2
 new-instance v3,Landroid/content/Intent;
 const-string v4,"android.intent.action.VIEW"
 invoke-direct {v3,v4},Landroid/content/Intent;-><init>(Ljava/lang/String;)V
 const-string v4,"application/vnd.android.package-archive"
 invoke-virtual {v3,v2,v4},Landroid/content/Intent;->setDataAndType(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/Intent;
 const/4 v4,1
 invoke-virtual {v3,v4},Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
 invoke-virtual {v0,v3},Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
 invoke-direct {p0},Lcom/ibopro/ultra/Updates;->exitRequired()V
 :try_end
 .catch Ljava/lang/Exception; {:try_start .. :try_end} :failed
 return-void
 :failed
 move-exception v1
 const-string v1,"No se pudo abrir el instalador. Revisa el permiso de instalación para Imperium TVHD."
 invoke-direct {p0},Lcom/ibopro/ultra/Updates;->exitRequired()V
 invoke-static {v0,v1},Lcom/ibopro/ultra/Updates;->toast(Landroid/app/Activity;Ljava/lang/String;)V
 return-void
 :check
 iget v3,p0,Lcom/ibopro/ultra/Updates;->installed:I
 if-gt v2,v3,:offer
 if-eqz v1,:done
 const-string v1,"Ya tienes la versión más reciente."
 if-gtz v2,:notice
 const-string v1,"No se pudo consultar la versión. Revisa el servidor y vuelve a intentarlo."
 :notice
 invoke-static {v0,v1},Lcom/ibopro/ultra/Updates;->toast(Landroid/app/Activity;Ljava/lang/String;)V
 return-void
 :offer
 const/4 v4,1
 sput-boolean v4,Lcom/ibopro/ultra/Updates;->prompted:Z
 new-instance v4,Landroid/app/AlertDialog$Builder;
 invoke-direct {v4,v0},Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V
 const-string v5,"Imperium TVHD · Actualización disponible"
 iget v6,p0,Lcom/ibopro/ultra/Updates;->required:I
 if-eqz v6,:title
 const-string v5,"Imperium TVHD · Actualización obligatoria"
 :title
 invoke-virtual {v4,v5},Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;
 new-instance v5,Ljava/lang/StringBuilder;
 const-string v6,"Versión instalada: "
 invoke-direct {v5,v6},Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V
 const-string v3,"0.0.3"
 invoke-virtual {v5,v3},Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
 const-string v6,"\nNueva versión: "
 invoke-virtual {v5,v6},Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
 iget-object v6,p0,Lcom/ibopro/ultra/Updates;->remoteName:Ljava/lang/String;
 if-nez v6,:named
 invoke-static {v2},Ljava/lang/String;->valueOf(I)Ljava/lang/String;
 move-result-object v6
 :named
 invoke-virtual {v5,v6},Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
 const-string v6,"\n\nElige Actualizar en el instalador para conservar tus listas y tu MAC. No desinstales la aplicación."
 invoke-virtual {v5,v6},Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
 invoke-virtual {v5},Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
 move-result-object v5
 invoke-virtual {v4,v5},Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;
 const-string v5,"Descargar"
 invoke-virtual {v4,v5,p0},Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;
 iget v6,p0,Lcom/ibopro/ultra/Updates;->required:I
 if-eqz v6,:optional
 const/4 v6,0
 invoke-virtual {v4,v6},Landroid/app/AlertDialog$Builder;->setCancelable(Z)Landroid/app/AlertDialog$Builder;
 const-string v5,"Salir"
 move-object v6,p0
 goto :negative
 :optional
 const-string v5,"Más tarde"
 const/4 v6,0
 :negative
 invoke-virtual {v4,v5,v6},Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;
 invoke-virtual {v4},Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;
 :done
 return-void
.end method

.method private exitRequired()V
 .locals 1
 iget v0,p0,Lcom/ibopro/ultra/Updates;->required:I
 if-eqz v0,:end
 const/4 v0,0
 sput-boolean v0,Lcom/ibopro/ultra/Updates;->prompted:Z
 iget-object v0,p0,Lcom/ibopro/ultra/Updates;->a:Landroid/app/Activity;
 invoke-virtual {v0},Landroid/app/Activity;->finish()V
 :end
 return-void
.end method

.method private static clean(Landroid/content/Context;Landroid/content/pm/PackageManager;Landroid/content/pm/PackageInfo;)V
 .locals 4
 :begin
 invoke-virtual {p0},Landroid/content/Context;->getCacheDir()Ljava/io/File;
 move-result-object v0
 if-eqz v0,:end
 new-instance v1,Ljava/io/File;
 const-string v2,"updates/Imperium-update.apk"
 invoke-direct {v1,v0,v2},Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
 invoke-virtual {v1},Ljava/io/File;->isFile()Z
 move-result v0
 if-eqz v0,:end
 invoke-virtual {v1},Ljava/io/File;->getAbsolutePath()Ljava/lang/String;
 move-result-object v0
 const/16 v2,64
 invoke-virtual {p1,v0,v2},Landroid/content/pm/PackageManager;->getPackageArchiveInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;
 move-result-object v0
 if-eqz v0,:end
 iget v2,v0,Landroid/content/pm/PackageInfo;->versionCode:I
 iget v3,p2,Landroid/content/pm/PackageInfo;->versionCode:I
 if-gt v2,v3,:end
 iget-object v2,p2,Landroid/content/pm/PackageInfo;->packageName:Ljava/lang/String;
 iget-object v3,v0,Landroid/content/pm/PackageInfo;->packageName:Ljava/lang/String;
 invoke-virtual {v2,v3},Ljava/lang/String;->equals(Ljava/lang/Object;)Z
 move-result v2
 if-eqz v2,:end
 iget-object v2,p2,Landroid/content/pm/PackageInfo;->signatures:[Landroid/content/pm/Signature;
 if-eqz v2,:end
 array-length v3,v2
 if-eqz v3,:end
 iget-object v3,v0,Landroid/content/pm/PackageInfo;->signatures:[Landroid/content/pm/Signature;
 invoke-static {v2,v3},Ljava/util/Arrays;->equals([Ljava/lang/Object;[Ljava/lang/Object;)Z
 move-result v2
 if-eqz v2,:end
 invoke-virtual {v1},Ljava/io/File;->delete()Z
 :finish
 .catch Ljava/lang/Exception; {:begin .. :finish} :skip
 goto :end
 :skip
 move-exception v0
 :end
 return-void
.end method


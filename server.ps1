
$publicPath = Join-Path $PSScriptRoot "public"
if (-Not (Test-Path $publicPath)) {
    New-Item -ItemType Directory -Path $publicPath | Out-Null
}

$indexPath = Join-Path $publicPath "index.html"
if (-Not (Test-Path $indexPath)) {
@"
<h1>伺服器啟動成功！</h1>
<p>這是自動建立的 index.html</p>
"@ | Out-File $indexPath -Encoding UTF8
}

Add-Type @"
using System.Net;
using System.Threading.Tasks;
public class SimpleServer {
    public static void Start(string prefix, string root) {
        HttpListener listener = new HttpListener();
        listener.Prefixes.Add(prefix);
        listener.Start();
        System.Console.WriteLine("Server running at " + prefix);
        Task.Run(async () => {
            while (true) {
                var ctx = await listener.GetContextAsync();
                string path = ctx.Request.Url.LocalPath.TrimStart('/');
                if (string.IsNullOrWhiteSpace(path)) path = "index.html";
                string file = System.IO.Path.Combine(root, path);
                if (System.IO.File.Exists(file)) {
                    byte[] data = System.IO.File.ReadAllBytes(file);
                    ctx.Response.OutputStream.Write(data, 0, data.Length);
                } else {
                    ctx.Response.StatusCode = 404;
                }
                ctx.Response.Close();
            }
        });
    }
}
"@

[SimpleServer]::Start("http://localhost:3000/", $publicPath)

while ($true) { Start-Sleep -Seconds 1 }

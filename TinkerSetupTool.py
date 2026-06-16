import os
import sys
import subprocess
import tkinter as tk
from tkinter import filedialog, messagebox, ttk
import configparser
import tempfile

class TinkerSetupTool:
    def __init__(self, root):
        self.root = root
        root.title("TINKER 安装包制作工具")
        root.geometry("750x600")
        root.resizable(True, True)

        # 变量
        self.source_dir = tk.StringVar()
        self.exe_list = []
        self.exe_combo = None
        self.app_name = tk.StringVar()
        self.app_version = tk.StringVar()
        self.publisher = tk.StringVar()
        self.copyright = tk.StringVar()
        self.icon_path = tk.StringVar()
        self.topright_bmp = tk.StringVar()
        self.output_dir = tk.StringVar()
        self.script_path = tk.StringVar()
        self.version_label = tk.StringVar()
        self.copyright_label = tk.StringVar()

        self.create_widgets()
        self.load_settings()

    def create_widgets(self):
        row = 0
        # 源目录
        tk.Label(self.root, text="源目录：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        frm = tk.Frame(self.root)
        frm.grid(row=row, column=1, columnspan=3, sticky='ew')
        tk.Entry(frm, textvariable=self.source_dir, width=50).pack(side=tk.LEFT, fill=tk.X, expand=True)
        tk.Button(frm, text="浏览...", command=self.browse_source).pack(side=tk.RIGHT)
        row += 1

        # 主程序
        tk.Label(self.root, text="主程序：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        self.exe_combo = ttk.Combobox(self.root, values=[], state='readonly', width=50)
        self.exe_combo.grid(row=row, column=1, columnspan=2, sticky='w')
        self.exe_combo.bind('<<ComboboxSelected>>', self.on_exe_selected)
        row += 1

        # 版本/版权信息
        tk.Label(self.root, text="版本信息：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        tk.Label(self.root, textvariable=self.version_label, anchor='w', relief='sunken', width=50).grid(row=row, column=1, columnspan=2, sticky='w')
        row += 1
        tk.Label(self.root, text="版权信息：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        tk.Label(self.root, textvariable=self.copyright_label, anchor='w', relief='sunken', width=50).grid(row=row, column=1, columnspan=2, sticky='w')
        row += 1

        # 分割线
        ttk.Separator(self.root, orient='horizontal').grid(row=row, column=0, columnspan=4, sticky='ew', pady=10)
        row += 1

        # 安装包信息
        tk.Label(self.root, text="程序名称：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        tk.Entry(self.root, textvariable=self.app_name, width=50).grid(row=row, column=1, columnspan=2, sticky='w')
        row += 1
        tk.Label(self.root, text="版本号：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        tk.Entry(self.root, textvariable=self.app_version, width=50).grid(row=row, column=1, columnspan=2, sticky='w')
        row += 1
        tk.Label(self.root, text="发布者：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        tk.Entry(self.root, textvariable=self.publisher, width=50).grid(row=row, column=1, columnspan=2, sticky='w')
        row += 1
        tk.Label(self.root, text="版权：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        tk.Entry(self.root, textvariable=self.copyright, width=50).grid(row=row, column=1, columnspan=2, sticky='w')
        row += 1

        # 图标
        tk.Label(self.root, text="安装包图标 (.ico)：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        frm = tk.Frame(self.root)
        frm.grid(row=row, column=1, columnspan=3, sticky='ew')
        tk.Entry(frm, textvariable=self.icon_path, width=50).pack(side=tk.LEFT, fill=tk.X, expand=True)
        tk.Button(frm, text="浏览...", command=self.browse_icon).pack(side=tk.RIGHT)
        row += 1

        # 右上角小图
        tk.Label(self.root, text="右上角小图 (bmp)：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        frm = tk.Frame(self.root)
        frm.grid(row=row, column=1, columnspan=3, sticky='ew')
        tk.Entry(frm, textvariable=self.topright_bmp, width=50).pack(side=tk.LEFT, fill=tk.X, expand=True)
        tk.Button(frm, text="浏览...", command=self.browse_topright).pack(side=tk.RIGHT)
        row += 1

        # 输出目录
        tk.Label(self.root, text="输出目录：").grid(row=row, column=0, sticky='e', padx=5, pady=5)
        frm = tk.Frame(self.root)
        frm.grid(row=row, column=1, columnspan=3, sticky='ew')
        tk.Entry(frm, textvariable=self.output_dir, width=50).pack(side=tk.LEFT, fill=tk.X, expand=True)
        tk.Button(frm, text="浏览...", command=self.browse_output).pack(side=tk.RIGHT)
        row += 1

        # 按钮
        btn_frame = tk.Frame(self.root)
        btn_frame.grid(row=row, column=0, columnspan=4, pady=10)
        tk.Button(btn_frame, text="生成脚本", command=self.generate_script, width=12).pack(side=tk.LEFT, padx=5)
        tk.Button(btn_frame, text="编译安装包", command=self.compile_installer, width=12).pack(side=tk.LEFT, padx=5)
        tk.Button(btn_frame, text="打开输出文件夹", command=self.open_output_folder, width=15).pack(side=tk.LEFT, padx=5)
        row += 1

        # 脚本预览
        self.script_preview = tk.Text(self.root, wrap='none', font=('Courier New', 9))
        self.script_preview.grid(row=row, column=0, columnspan=4, sticky='nsew', padx=5, pady=5)
        self.root.grid_rowconfigure(row, weight=1)
        self.root.grid_columnconfigure(1, weight=1)

    def browse_source(self):
        d = filedialog.askdirectory()
        if d:
            self.source_dir.set(d)
            self.update_exe_list(d)

    def update_exe_list(self, path):
        exes = [f for f in os.listdir(path) if f.lower().endswith('.exe')]
        self.exe_combo['values'] = exes
        if exes:
            self.exe_combo.current(0)
            self.on_exe_selected(None)
        else:
            self.version_label.set("")
            self.copyright_label.set("")

    def on_exe_selected(self, event):
        exe = self.exe_combo.get()
        if not exe:
            return
        fullpath = os.path.join(self.source_dir.get(), exe)
        # 使用 Windows 原生 API 读取版本信息
        try:
            import ctypes
            from ctypes import wintypes
            size = ctypes.windll.version.GetFileVersionInfoSizeW(fullpath, None)
            if size:
                data = ctypes.create_string_buffer(size)
                if ctypes.windll.version.GetFileVersionInfoW(fullpath, 0, size, data):
                    subblock = "\\VarFileInfo\\Translation"
                    trans = None
                    length = wintypes.UINT()
                    ctypes.windll.version.VerQueryValueW(data, subblock, ctypes.byref(trans), ctypes.byref(length))
                    if trans and length.value >= 4:
                        lang = ctypes.c_ushort.from_address(trans).value
                        cp = ctypes.c_ushort.from_address(trans+2).value
                        # 版本号
                        subblock = f"\\StringFileInfo\\{lang:04x}{cp:04x}\\FileVersion"
                        ver_ptr = None
                        ctypes.windll.version.VerQueryValueW(data, subblock, ctypes.byref(ver_ptr), ctypes.byref(length))
                        if ver_ptr:
                            ver = ctypes.wstring_at(ver_ptr)
                            self.version_label.set(ver)
                            if not self.app_version.get():
                                self.app_version.set(ver)
                        # 产品名
                        subblock = f"\\StringFileInfo\\{lang:04x}{cp:04x}\\ProductName"
                        prod_ptr = None
                        ctypes.windll.version.VerQueryValueW(data, subblock, ctypes.byref(prod_ptr), ctypes.byref(length))
                        if prod_ptr:
                            prod = ctypes.wstring_at(prod_ptr)
                            if not self.app_name.get():
                                self.app_name.set(prod)
                        # 版权
                        subblock = f"\\StringFileInfo\\{lang:04x}{cp:04x}\\LegalCopyright"
                        cp_ptr = None
                        ctypes.windll.version.VerQueryValueW(data, subblock, ctypes.byref(cp_ptr), ctypes.byref(length))
                        if cp_ptr:
                            cp_text = ctypes.wstring_at(cp_ptr)
                            self.copyright_label.set(cp_text)
                            if not self.copyright.get():
                                self.copyright.set(cp_text)
        except Exception as e:
            print("读取版本信息失败:", e)

    def browse_icon(self):
        f = filedialog.askopenfilename(filetypes=[("图标文件", "*.ico")])
        if f:
            self.icon_path.set(f)

    def browse_topright(self):
        f = filedialog.askopenfilename(filetypes=[("BMP文件", "*.bmp")])
        if f:
            self.topright_bmp.set(f)

    def browse_output(self):
        d = filedialog.askdirectory()
        if d:
            self.output_dir.set(d)

    def generate_script(self):
        out_dir = self.output_dir.get()
        if not out_dir:
            messagebox.showerror("错误", "请选择输出目录")
            return
        os.makedirs(out_dir, exist_ok=True)
        script = os.path.join(out_dir, "TINKER_Setup.nsi")
        self.script_path.set(script)

        # 收集参数
        app_name = self.app_name.get().strip() or "MyApp"
        app_ver = self.app_version.get().strip() or "1.0.0"
        publisher = self.publisher.get().strip() or "Unknown"
        copyright_text = self.copyright.get().strip()
        src_root = self.source_dir.get().replace("\\", "/")
        main_exe = self.exe_combo.get()
        icon = self.icon_path.get().replace("\\", "/")
        top_bmp = self.topright_bmp.get().replace("\\", "/")

        if not src_root:
            messagebox.showerror("错误", "请选择源目录")
            return
        if not main_exe:
            messagebox.showerror("错误", "请选择主程序")
            return

        # 生成 NSIS 脚本（注意：必须使用系统默认编码，否则 NSIS 报错）
        content = f';===================== 配置区 =====================\n'
        content += f'!define APP_NAME        "{app_name}"\n'
        content += f'!define APP_VER         "{app_ver}"\n'
        content += f'!define APP_PUBLISHER   "{publisher}"\n'
        content += f'!define APP_COPYRIGHT   "{copyright_text}"\n'
        content += f'!define APP_DIR_NAME    "{app_name}"\n'
        content += f'!define SOURCE_ROOT     "{src_root}"\n'
        content += f'!define MAIN_EXE        "{main_exe}"\n'
        content += f'!define OUT_EXE_NAME    "{app_name}_{app_ver}_Setup.exe"\n'
        if icon and os.path.exists(icon):
            content += f'!define MUI_ICON        "{icon}"\n'
            content += f'!define MUI_UNICON      "{icon}"\n'
        if top_bmp and os.path.exists(top_bmp):
            content += f'!define PAGE_RIGHT_BMP  "{top_bmp}"\n'
        content += ';===============================================================================\n\n'
        content += '!include "MUI2.nsh"\n'
        content += '!include "LogicLib.nsh"\n\n'
        content += f'Name "${{APP_NAME}} 安装"\n'
        content += f'OutFile "${{OUT_EXE_NAME}}"\n'
        content += f'BrandingText "${{APP_NAME}} ${{APP_VER}}"\n'
        content += f'InstallDir "$PROGRAMFILES\\${{APP_DIR_NAME}}"\n'
        content += 'SetCompressor /SOLID lzma\n'
        content += 'SetCompressorDictSize 64\n'
        content += 'RequestExecutionLevel admin\n\n'
        content += '!define MUI_WINDOWTEXTCOLOR 0x000000\n'
        content += '!define MUI_BGCOLOR 0xFFFFFF\n'
        content += '!define MUI_HEADERIMAGE_RIGHT\n'
        content += '!ifdef PAGE_RIGHT_BMP\n'
        content += '    !define MUI_HEADERIMAGE_BITMAP "${PAGE_RIGHT_BMP}"\n'
        content += '!endif\n\n'
        content += '!insertmacro MUI_PAGE_DIRECTORY\n'
        content += '!insertmacro MUI_PAGE_INSTFILES\n'
        content += '!insertmacro MUI_PAGE_FINISH\n\n'
        content += '!insertmacro MUI_LANGUAGE "SimpChinese"\n\n'
        content += f'Section "安装 ${{APP_NAME}}"\n'
        content += '    SetOutPath "$INSTDIR"\n'
        content += '    File /r "${SOURCE_ROOT}\\*.*"\n\n'
        content += f'    CreateDirectory "$SMPROGRAMS\\${{APP_NAME}}"\n'
        content += f'    CreateShortcut "$SMPROGRAMS\\${{APP_NAME}}\\${{APP_NAME}}.lnk" "$INSTDIR\\${{MAIN_EXE}}"\n\n'
        content += '    WriteUninstaller "$INSTDIR\\uninstall.exe"\n'
        content += 'SectionEnd\n\n'
        content += 'Section Uninstall\n'
        content += f'    Delete "$SMPROGRAMS\\${{APP_NAME}}\\${{APP_NAME}}.lnk"\n'
        content += f'    RMDir /r "$SMPROGRAMS\\${{APP_NAME}}"\n'
        content += '    RMDir /r "$INSTDIR"\n'
        content += 'SectionEnd\n'

        # 以系统默认编码（简体中文 Windows 下为 GBK）写入文件
        with open(script, 'w', encoding='mbcs') as f:
            f.write(content)
        # 预览
        self.script_preview.delete(1.0, tk.END)
        self.script_preview.insert(1.0, content)
        messagebox.showinfo("成功", f"脚本已生成：{script}")

    def compile_installer(self):
        script = self.script_path.get()
        if not script or not os.path.exists(script):
            messagebox.showerror("错误", "请先生成脚本")
            return
        # 查找 makensis.exe
        makensis = self.find_makensis()
        if not makensis:
            messagebox.showerror("错误", "未找到 NSIS 编译器 (makensis.exe)。请安装 NSIS。")
            return
        try:
            cmd = [makensis, script]
            self.script_preview.insert(tk.END, f"\n\n正在运行: {' '.join(cmd)}\n")
            self.root.update()
            result = subprocess.run(cmd, capture_output=True, text=True, encoding='mbcs')
            self.script_preview.insert(tk.END, result.stdout)
            self.script_preview.insert(tk.END, result.stderr)
            if result.returncode == 0:
                messagebox.showinfo("成功", "编译完成！")
                self.open_output_folder()
            else:
                messagebox.showerror("编译失败", "请查看预览窗口中的错误信息")
        except Exception as e:
            messagebox.showerror("错误", str(e))

    def find_makensis(self):
        # 常见安装路径
        common = [
            r"C:\Program Files (x86)\NSIS\makensis.exe",
            r"C:\Program Files\NSIS\makensis.exe",
            r"D:\Program Files\NSIS\makensis.exe"
        ]
        for p in common:
            if os.path.exists(p):
                return p
        # 尝试从 PATH 中查找
        for d in os.environ.get("PATH", "").split(os.pathsep):
            exe = os.path.join(d, "makensis.exe")
            if os.path.exists(exe):
                return exe
        return None

    def open_output_folder(self):
        out_dir = self.output_dir.get()
        if out_dir and os.path.exists(out_dir):
            os.startfile(out_dir)
        else:
            messagebox.showwarning("警告", "输出目录不存在")

    def load_settings(self):
        ini = os.path.join(os.path.dirname(sys.argv[0]), "TinkerTool.ini")
        if os.path.exists(ini):
            config = configparser.ConfigParser()
            config.read(ini, encoding='utf-8')
            if 'Settings' in config:
                self.source_dir.set(config['Settings'].get('SourceDir', ''))
                self.output_dir.set(config['Settings'].get('OutputDir', ''))
                self.app_name.set(config['Settings'].get('AppName', ''))
                self.app_version.set(config['Settings'].get('AppVersion', ''))
                self.publisher.set(config['Settings'].get('Publisher', ''))
                self.copyright.set(config['Settings'].get('Copyright', ''))
                self.icon_path.set(config['Settings'].get('IconPath', ''))
                self.topright_bmp.set(config['Settings'].get('TopRightBmp', ''))
                if self.source_dir.get():
                    self.update_exe_list(self.source_dir.get())

    def save_settings(self):
        config = configparser.ConfigParser()
        config['Settings'] = {
            'SourceDir': self.source_dir.get(),
            'OutputDir': self.output_dir.get(),
            'AppName': self.app_name.get(),
            'AppVersion': self.app_version.get(),
            'Publisher': self.publisher.get(),
            'Copyright': self.copyright.get(),
            'IconPath': self.icon_path.get(),
            'TopRightBmp': self.topright_bmp.get(),
        }
        ini = os.path.join(os.path.dirname(sys.argv[0]), "TinkerTool.ini")
        with open(ini, 'w', encoding='utf-8') as f:
            config.write(f)

    def on_closing(self):
        self.save_settings()
        self.root.destroy()

if __name__ == "__main__":
    root = tk.Tk()
    app = TinkerSetupTool(root)
    root.protocol("WM_DELETE_WINDOW", app.on_closing)
    root.mainloop()
"""Windows GUI for converting PMD sprites to DMI."""

import queue
import threading
import tkinter as tk
from pathlib import Path
from tkinter import filedialog, messagebox, ttk

from tools.pmd_dmi.converter import ConversionResult, convert


class App(tk.Tk):
    def __init__(self) -> None:
        super().__init__()
        self.title("PMD Sprite to DMI")
        self.resizable(True, False)
        self.source = tk.StringVar()
        self.output = tk.StringVar()
        self.status = tk.StringVar(value="Select a sprite folder containing AnimData.xml.")
        self.results: queue.Queue[tuple[Path, ConversionResult | None, str | None]] = queue.Queue()

        frame = ttk.Frame(self, padding=16)
        frame.grid(sticky="nsew")
        frame.columnconfigure(1, weight=1)
        ttk.Label(frame, text="Sprite folder").grid(row=0, column=0, sticky="w", pady=5)
        ttk.Entry(frame, textvariable=self.source, width=58).grid(row=0, column=1, sticky="ew", padx=8)
        ttk.Button(frame, text="Browse...", command=self.choose_source).grid(row=0, column=2)
        ttk.Label(frame, text="Output DMI").grid(row=1, column=0, sticky="w", pady=5)
        ttk.Entry(frame, textvariable=self.output).grid(row=1, column=1, sticky="ew", padx=8)
        ttk.Button(frame, text="Browse...", command=self.choose_output).grid(row=1, column=2)
        ttk.Label(frame, textvariable=self.status, wraplength=560).grid(row=2, column=0, columnspan=3, sticky="w", pady=(12, 8))
        self.button = ttk.Button(frame, text="Convert", command=self.start_conversion)
        self.button.grid(row=3, column=2, sticky="e")
        self.columnconfigure(0, weight=1)

    def choose_source(self) -> None:
        selected = filedialog.askdirectory(parent=self, title="Select PMD sprite folder")
        if selected:
            folder = Path(selected)
            self.source.set(str(folder))
            self.output.set(str(folder.parent / f"{folder.name}.dmi"))

    def choose_output(self) -> None:
        selected = filedialog.asksaveasfilename(
            parent=self, title="Save DMI", defaultextension=".dmi",
            filetypes=[("BYOND icon", "*.dmi")],
            initialfile=Path(self.output.get()).name if self.output.get() else "sprites.dmi",
        )
        if selected:
            self.output.set(selected)

    def start_conversion(self) -> None:
        source, output = self.source.get().strip(), self.output.get().strip()
        if not source or not output:
            messagebox.showerror("Missing path", "Choose both a sprite folder and an output DMI.", parent=self)
            return
        if Path(output).exists() and not messagebox.askyesno(
            "Replace file?", f"The output already exists:\n{output}\n\nReplace it?", parent=self
        ):
            return
        self.button.configure(state="disabled")
        self.status.set("Converting... Please wait.")
        threading.Thread(target=self.worker, args=(Path(source), Path(output)), daemon=True).start()
        self.after(100, self.check_result)

    def worker(self, source: Path, output: Path) -> None:
        try:
            self.results.put((output, convert(source, output), None))
        except Exception as error:
            self.results.put((output, None, f"{type(error).__name__}: {error}"))

    def check_result(self) -> None:
        try:
            output, result, error = self.results.get_nowait()
        except queue.Empty:
            self.after(100, self.check_result)
            return
        self.button.configure(state="normal")
        if error is not None:
            self.status.set("Conversion failed.")
            messagebox.showerror("Conversion failed", error, parent=self)
            return
        if result is None:
            self.status.set("Conversion failed.")
            messagebox.showerror("Conversion failed", "Conversion returned no result.", parent=self)
            return
        self.status.set(f"Saved {result.states} states ({result.directional_frames} directional frames), {result.width}x{result.height} pixels per icon.")
        messagebox.showinfo("Conversion complete", f"{self.status.get()}\n\n{output}", parent=self)


if __name__ == "__main__":
    App().mainloop()

//! Copyright (c) 2026 LunaGrid contributors. SPDX-License-Identifier: MIT OR Apache-2.0
//! Local Windows CurrentUser DPAPI storage. No plaintext fallback, no secrets on command lines.
use serde::{Serialize, de::DeserializeOwned};
use std::path::PathBuf;
const ERROR: &str = "Could not access encrypted local storage.";

pub(crate) fn available() -> bool { cfg!(target_os="windows") && std::env::var_os("GRIDCRAFT_NO_PREFS").is_none() }
fn path(name: &str) -> Result<PathBuf, &'static str> {
    if !available() { return Err(ERROR); }
    let root = std::env::var_os("LOCALAPPDATA").ok_or(ERROR)?;
    Ok(PathBuf::from(root).join("LunaGrid").join("assistant").join(name))
}
#[cfg(target_os="windows")]
fn crypt(bytes: &[u8], encrypt: bool) -> Result<Vec<u8>, &'static str> {
    use std::{io::Write, process::{Command, Stdio}, os::windows::process::CommandExt};
    let exe = PathBuf::from(std::env::var_os("SystemRoot").ok_or(ERROR)?)
        .join("System32").join("WindowsPowerShell").join("v1.0").join("powershell.exe");
    let script = if encrypt {
        "$ErrorActionPreference='Stop'; Add-Type -AssemblyName System.Security; $b=[Convert]::FromBase64String([Console]::In.ReadToEnd()); $o=[Security.Cryptography.ProtectedData]::Protect($b,$null,[Security.Cryptography.DataProtectionScope]::CurrentUser); [Console]::Out.Write([Convert]::ToBase64String($o))"
    } else {
        "$ErrorActionPreference='Stop'; Add-Type -AssemblyName System.Security; $b=[Convert]::FromBase64String([Console]::In.ReadToEnd()); $o=[Security.Cryptography.ProtectedData]::Unprotect($b,$null,[Security.Cryptography.DataProtectionScope]::CurrentUser); [Console]::Out.Write([Convert]::ToBase64String($o))"
    };
    let mut child = Command::new(exe).args(["-NoLogo","-NoProfile","-NonInteractive","-Command",script])
        .creation_flags(0x08000000).stdin(Stdio::piped()).stdout(Stdio::piped()).stderr(Stdio::null()).spawn().map_err(|_|ERROR)?;
    let encoded = gridcraft_engine::io::base64_encode(bytes);
    // Feed input on a separate thread while wait_with_output drains stdout (large histories).
    let mut input = child.stdin.take().ok_or(ERROR)?;
    let writer = std::thread::spawn(move || input.write_all(encoded.as_bytes()));
    let output = child.wait_with_output().map_err(|_|ERROR)?;
    writer.join().map_err(|_|ERROR)?.map_err(|_|ERROR)?;
    if !output.status.success() { return Err(ERROR); }
    gridcraft_engine::io::base64_decode(std::str::from_utf8(&output.stdout).map_err(|_|ERROR)?.trim()).ok_or(ERROR)
}
#[cfg(not(target_os="windows"))]
fn crypt(_: &[u8], _: bool) -> Result<Vec<u8>, &'static str> { Err(ERROR) }
pub(crate) fn load<T: DeserializeOwned>(name: &str) -> Result<Option<T>, &'static str> {
    let p = path(name)?;
    let bytes = match std::fs::read(p) { Ok(b)=>b, Err(e) if e.kind()==std::io::ErrorKind::NotFound=>return Ok(None), Err(_)=>return Err(ERROR) };
    if bytes.len()>16_000_000 { return Err(ERROR); }
    serde_json::from_slice(&crypt(&bytes,false)?).map(Some).map_err(|_|ERROR)
}
pub(crate) fn save<T: Serialize>(name: &str, data: &T) -> Result<(), &'static str> {
    let p=path(name)?;
    let bytes=serde_json::to_vec(data).map_err(|_|ERROR)?;
    if bytes.len()>8_000_000 { return Err(ERROR); }
    let encrypted=crypt(&bytes,true)?;
    std::fs::create_dir_all(p.parent().ok_or(ERROR)?).map_err(|_|ERROR)?;
    // Rename replaces the destination atomically on supported Windows filesystems.
    let tmp=p.with_extension("tmp");
    std::fs::write(&tmp,encrypted).map_err(|_|ERROR)?;
    std::fs::rename(&tmp,&p).map_err(|_|ERROR)
}
pub(crate) fn delete(name: &str) -> Result<(), &'static str> {
    let p=path(name)?;
    for file in [&p,&p.with_extension("tmp")] { match std::fs::remove_file(file) { Ok(())=>{}, Err(e) if e.kind()==std::io::ErrorKind::NotFound=>{}, Err(_)=>return Err(ERROR) } }
    Ok(())
}

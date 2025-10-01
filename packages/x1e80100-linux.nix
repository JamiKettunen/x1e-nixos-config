{
  lib,
  fetchFromGitLab,
  buildLinux,
  linuxPackagesFor,
  fetchpatch,
  fetchurl,
  b4,
  ...
}:

linuxPackagesFor (buildLinux {
  src = fetchFromGitLab {
    owner = "linaro/arm64-laptops";
    repo = "linux";
    rev = "4a9b759f28636aa25db450062fd9453511d530d9";
    forceFetchGit = true;
    nativeBuildInputs = [ b4 ];
    preFetch = "export ${lib.toShellVar "NIX_PREFETCH_GIT_CHECKOUT_HOOK" ''
      pushd "$dir"
      git config user.name "nix"
      git config user.email "nix"

      git fetch 'https://git.codelinaro.org/stephan.gerhold/linux.git' be611e02a1d79ffed11c0bd969ac4a08c0367438

      # EL2 improvements by Stephan Gerhold
      git cherry-pick 4a9b759f28636aa25db450062fd9453511d530d9..be611e02a1d79ffed11c0bd969ac4a08c0367438

      # arm64: dts: qcom: x1e80100-lenovo-yoga-slim7x: add Bluetooth support
      b4 shazam --use-version 3 'https://lore.kernel.org/lkml/20250624-slim7x-bt-v3-1-7ada18058419@oldschoolsolutions.biz/'

      # Collect some stats
      du -sh .git

      popd
    ''}";

    # Should be reproducible if you do the above range cherry-picks and b4 commands manually.
    hash = "sha256-4PhRmiMcHOGOBlL+xW2lNkmSe3vgMr/+tcV8BSSzFKM=";
  };
  version = "6.17.0";
  #defconfig = "johan_defconfig";

  # Avoid 20+ minute builds (just 3m without) by not compiling in random stuff outside what specified above
  # FIXME: stuck in stage 1 initramfs of liveiso at least
  #autoModules = false;
  #enableCommonConfig = false;

  kernelPatches = [
    {
      name = "Add slim7x EC driver";
      # From: https://lore.kernel.org/lkml/20241219200821.8328-1-maccraft123mc@gmail.com/
      patch = ./lenovo-yoga-slim7x-ec.patch;
    }

    # Camera fixups
    {
      # Based on:
      # https://github.com/alexVinarskis/linux-x1e80100-zenbook-a14/pull/1
      # Apparently this option should be interpreted by userspace, so rotating
      # in the kernel should not be needed.
      name = "rotation = <180>;";
      patch = ./lenovo-yoga-slim7x-camera-rotation.patch;
    }
  ];

  # TODO: Look into the errors and remove this.
  ignoreConfigErrors = true;

  structuredExtraConfig = with lib.kernel; {
    VIRTUALIZATION = yes;
    KVM = yes;
    MAGIC_SYSRQ = yes;
    EC_LENOVO_YOGA_SLIM7X = module;

    # Stuff to reduce compile times.
    ACPI = no;

    HOTPLUG_PCI = no;

    ARCH_ACTIONS = no;
    ARCH_AIROHA = no;
    ARCH_SUNXI = no;
    ARCH_ALPINE = no;
    ARCH_APPLE = no;
    ARCH_AXIADO = no;
    ARCH_BCM = no;
    ARCH_BCM2835 = no;
    ARCH_BCM_IPROC = no;
    ARCH_BCMBCA = no;
    ARCH_BRCMSTB = no;
    ARCH_BERLIN = no;
    ARCH_BLAIZE = no;
    ARCH_CIX = no;
    ARCH_EXYNOS = no;
    ARCH_SPARX5 = no;
    ARCH_K3 = no;
    ARCH_LG1K = no;
    ARCH_HISI = no;
    ARCH_KEEMBAY = no;
    ARCH_MEDIATEK = no;
    ARCH_MESON = no;
    ARCH_MVEBU = no;
    ARCH_NXP = no;
    ARCH_LAYERSCAPE = no;
    ARCH_MXC = no;
    ARCH_S32 = no;
    ARCH_MA35 = no;
    ARCH_NPCM = no;
    ARCH_REALTEK = no;
    ARCH_RENESAS = no;
    ARCH_ROCKCHIP = no;
    ARCH_SEATTLE = no;
    ARCH_INTEL_SOCFPGA = no;
    ARCH_SOPHGO = no;
    ARCH_STM32 = no;
    ARCH_SYNQUACER = no;
    ARCH_TEGRA = no;
    ARCH_TESLA_FSD = no;
    ARCH_SPRD = no;
    ARCH_THUNDER = no;
    ARCH_THUNDER2 = no;
    ARCH_UNIPHIER = no;
    ARCH_VEXPRESS = no;
    ARCH_VISCONTI = no;
    ARCH_XGENE = no;
    ARCH_ZYNQMP = no;

    DRM_NOUVEAU = no;
    DRM_ETNAVIV = no;
    DRM_HISI_HIBMC = no;
    DRM_HISI_KIRIN = no;
    DRM_LIMA = no;
    DRM_PANFROST = no;
    DRM_PANTHOR = no;
    DRM_TIDSS = no;
    DRM_POWERVR = no;

    WLAN_VENDOR_ADMTEK = no;
    WLAN_VENDOR_ATMEL = no;
    WLAN_VENDOR_BROADCOM = no;
    WLAN_VENDOR_INTEL = no;
    WLAN_VENDOR_INTERSIL = no;
    WLAN_VENDOR_MARVELL = no;
    WLAN_VENDOR_MEDIATEK = no;
    WLAN_VENDOR_MICROCHIP = no;
    WLAN_VENDOR_PURELIFI = no;
    WLAN_VENDOR_RALINK = no;
    WLAN_VENDOR_REALTEK = no;
    WLAN_VENDOR_RSI = no;
    WLAN_VENDOR_SILABS = no;
    WLAN_VENDOR_ST = no;
    WLAN_VENDOR_TI = no;
    WLAN_VENDOR_ZYDAS = no;
    WLAN_VENDOR_QUANTENNA = no;
    SND_DRIVERS = no;
    SND_PCI = no;

    # JAMI: OWN EXTRAS FROM CHIMERA
    # TODO: clang thinlto, efi zstd zboot, ..
    EC_QCOM_X1E_IT8987 = module;
    MODULE_COMPRESS = yes;
    MODULE_COMPRESS_ZSTD = yes;
    SECURITY_YAMA = yes;
    USB_ANNOUNCE_NEW_DEVICES = yes;
    USB_USBNET = module;
    USB_NET_RNDIS_HOST = module;
    HIDRAW = yes;
    INPUT_UINPUT = module;
    HID_NINTENDO = module;
    NINTENDO_FF = yes;
    EXFAT_FS = module;
    USB_ACM = module;
    USB_NET_CDC_EEM = module;
    USB_NET_HUAWEI_CDC_NCM = module;
    USB_NET_CDC_MBIM = module;
    PHONET = module;
    USB_CDC_PHONET = module;
    USB_CDC_COMPOSITE = module;
    USB_CONFIGFS_ACM = yes;
    USB_G_ACM_MS = module;
    USB_G_NCM = module;
    NTSYNC = module;
    # FIXME: make "nix build" happy.. (due to iso-image.nix)
    #ISO9660_FS = module;
    #SQUASHFS = module;
    #ISO9660_FS = yes;
    #SQUASHFS = yes;
    #SQUASHFS_FILE_DIRECT = yes;
    #SQUASHFS_DECOMP_MULTI_PERCPU = yes;
    #SQUASHFS_LZ4 = yes;
    #SQUASHFS_LZO = yes;
    #SQUASHFS_XZ = yes;
    #SQUASHFS_ZSTD = yes;
    #USB_UAS = module;
    #BLK_DEV_MD = module;
    #MD_RAID0 = module;
    # TODO: presume below needed?
    #MD_RAID1 = module;
    #MD_RAID10 = module;
    #MD_RAID456 = module;
    # FIXME: stage1 fails for non-sensical reasons without some built-ins, using the interactive shell to mount nix-store.squashfs works...
    #BLK_DEV_DM = yes;
  };
})

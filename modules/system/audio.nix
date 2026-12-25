{
  # Replaced the old hardware.pulseaudio option
  services.pulseaudio.enable = false;

  # Lets PipeWire claim realtime scheduling priority (fewer crackles)
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    wireplumber.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true; # needed for 32-bit games / Wine / Steam
    pulse.enable = true;
    # jack.enable = true;    # uncomment only if you use JACK audio apps
  };
}

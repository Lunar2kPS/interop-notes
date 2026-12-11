# Default Environment
I typically use Git Bash on Windows, or Bash on Mac/Linux, so I prefer any command-line instructions to be written for bash scripts and terminals, not powershell.

Regardless of platform, I always prefer using forward slashes for filesystem paths. Only when (say, on Windows) it is absolutely necessary to interop with low-level, native platforms that must use backslashes, will I use backslashes, and only in that very isolated instance, in the internals of my logic. My public-facing API will still prefer and use forward slashes everywhere.

When using containerization (Docker Images/Containers), please note that I don't use Docker due to licensing reasons, and instead, use Podman (including but not limited to Podman Compose, as well).

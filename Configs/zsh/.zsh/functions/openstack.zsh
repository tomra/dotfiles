openstack() {
    # -------------------------------------------------------------------------
    # openstack server show
    # -------------------------------------------------------------------------
    if [[ "$1" == "server" && "$2" == "show" ]]; then
        shift 2

        local show_full=0
        local -a args

        for arg in "$@"; do
            if [[ "$arg" == "--full" ]]; then
                show_full=1
                continue
            fi

            if [[ "$arg" == "-f" ||
                  "$arg" == "--format" ||
                  "$arg" == --format=* ||
                  "$arg" == "-c" ||
                  "$arg" == "--column" ||
                  "$arg" == --column=* ]]; then
                show_full=1
            fi

            args+=("$arg")
        done

        if (( show_full )); then
            command openstack server show "${args[@]}"
        else
            command openstack server show "${args[@]}" \
                -c name \
                -c status \
                -c flavor \
                -c image \
                -c addresses \
                -c OS-EXT-SRV-ATTR:host \
                -c OS-EXT-AZ:availability_zone \
                -c OS-EXT-SRV-ATTR:instance_name \
                -c OS-EXT-SRV-ATTR:root_device_name \
                -c OS-EXT-STS:power_state \
                -c OS-EXT-STS:task_state \
                -c OS-EXT-STS:vm_state \
                -c OS-SRV-USG:launched_at \
                -c created \
                -c description \
                -c host_status \
                -c progress \
                -c project_id \
                -c properties \
                -c security_groups \
                -c server_groups \
                -c tags \
                -c updated \
                -c user_id \
                -c volumes_attached
        fi

    # -------------------------------------------------------------------------
    # openstack hypervisor show
    # Resolve a resource-provider name to its UUID.
    # -------------------------------------------------------------------------
    elif [[ "$1" == "hypervisor" && "$2" == "show" ]]; then
        shift 2

        local -a args
        local skip_next=0

        for arg in "$@"; do
            if (( skip_next )); then
                args+=("$arg")
                skip_next=0
                continue
            fi

            # Options whose value is the following argument
            if [[ "$arg" == "-f" ||
                  "$arg" == "--format" ||
                  "$arg" == "-c" ||
                  "$arg" == "--column" ||
                  "$arg" == "--prefix" ||
                  "$arg" == "--max-width" ]]; then
                args+=("$arg")
                skip_next=1
                continue
            fi

            # Options without a separate value
            if [[ "$arg" == -* ]]; then
                args+=("$arg")
                continue
            fi

            # Already a UUID?
            if [[ "$arg" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
                args+=("$arg")
                continue
            fi

            # Try to resolve resource provider name -> UUID
            local rp_uuid
            rp_uuid=$(command openstack resource provider list \
                --name "$arg" \
                -c UUID \
                -f value 2>/dev/null)

            if [[ -n "$rp_uuid" ]]; then
                args+=("$rp_uuid")
            else
                args+=("$arg")
            fi
        done

        command openstack hypervisor show "${args[@]}"

    # -------------------------------------------------------------------------
    # openstack resource provider show
    # Resolve a resource-provider name to its UUID.
    # -------------------------------------------------------------------------
    elif [[ "$1" == "resource" && "$2" == "provider" && "$3" == "show" ]]; then
        shift 3

        local -a args
        local skip_next=0

        for arg in "$@"; do
            if (( skip_next )); then
                args+=("$arg")
                skip_next=0
                continue
            fi

            # Options whose value is the following argument
            if [[ "$arg" == "-f" ||
                  "$arg" == "--format" ||
                  "$arg" == "-c" ||
                  "$arg" == "--column" ||
                  "$arg" == "--prefix" ||
                  "$arg" == "--max-width" ]]; then
                args+=("$arg")
                skip_next=1
                continue
            fi

            # Options without a separate value
            if [[ "$arg" == -* ]]; then
                args+=("$arg")
                continue
            fi

            # Already a UUID?
            if [[ "$arg" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
                args+=("$arg")
                continue
            fi

            # Try to resolve resource provider name -> UUID
            local rp_uuid
            rp_uuid=$(command openstack resource provider list \
                --name "$arg" \
                -c UUID \
                -f value 2>/dev/null)

            if [[ -n "$rp_uuid" ]]; then
                args+=("$rp_uuid")
            else
                args+=("$arg")
            fi
        done

        command openstack resource provider show "${args[@]}"

    # -------------------------------------------------------------------------
    # Everything else: execute normal OpenStack CLI
    # -------------------------------------------------------------------------
    else
        command openstack "$@"
    fi
}

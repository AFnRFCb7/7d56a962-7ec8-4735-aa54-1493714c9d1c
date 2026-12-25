
{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    let
                        check =
                            { config , lib , options , pkgs , ... } :
                                {
                                    config.check.output =
                                        config.check.configuration.runNixOSTest
                                            {
                                                name = "check" ;
                                                nodes.local =
                                                    let
                                                        failure = config.internal.execute config.check.configuration ;
                                                        in
                                                            { config , ... } :
                                                                {
                                                                    config.environment.systemPackages = [ failure ] ;
                                                                } ;
                                                testScript =
                                                    ''
                                                        local.wait_for_unit("multi-user.target")
                                                        local.fail("failure")
                                                        local.succeed("if test -e ${ config.check.configuration.flag } ; then cat /build/flag ; fi")
                                                        local.succeed("test ! -e ${ config.check.configuration.flag }")
                                                    '' ;
                                        } ;
                                    key = "6411564753423742" ;
                                    options.check =
                                        {
                                            configuration =
                                                {
                                                    flag = lib.mkOption { default = "/build/flag" ; type = lib.types.str ; } ;
                                                    invocations =
                                                        lib.mkOption
                                                            {
                                                                default = [ ] ;
                                                                type =
                                                                    let
                                                                        type =
                                                                            lib.types.submodule
                                                                                {
                                                                                    options =
                                                                                        {
                                                                                            arguments = lib.mkOption { default = [ ] ; type = lib.types.listOf lib.types.str ; } ;
                                                                                            standard-error = lib.mkOption { type = lib.types.str ; } ;
                                                                                            standard-input = lib.mkOption { default = null ; type = lib.types.nullOr lib.types.str ; } ;
                                                                                        } ;
                                                                                } ;
                                                                        in
                                                                            lib.types.addCheck
                                                                                ( lib.types.listOf type )
                                                                                (
                                                                                    invocations :
                                                                                        builtins.length invocations ==
                                                                                            builtins.length
                                                                                                (
                                                                                                    lib.unique
                                                                                                        (
                                                                                                            builtins.map
                                                                                                                (
                                                                                                                    invocation :
                                                                                                                        {
                                                                                                                            inherit ( invocation ) arguments standard-input ;
                                                                                                                        }
                                                                                                                )
                                                                                                                invocations
                                                                                                        )
                                                                                                )
                                                                                ) ;
                                                            } ;
                                                    runNixOSTest = lib.mkOption { default = pkgs.testers.runNixOSTest ; type = lib.types.functionTo lib.types.package ; } ;
                                                    packages = builtins.mapAttrs ( name : value : lib.mkOption { default = null ; type = lib.types.nullOr lib.types.package ; } ) options.configuration.packages ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        checks =
                            { config , lib , pkgs , ... } :
                                {
                                    config.checks =
                                        [
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        check.configuration =
                                                                                            {
                                                                                                invocations =
                                                                                                    [
                                                                                                        {
                                                                                                            arguments = [ "7137711633826735" "8857217555231995" ] ;
                                                                                                            standard-error = builtins.toJSON ( { arguments = [ "7137711633826735" "8857217555231995" ] ; standard-input = "5226727327238584" ; } ) ;
                                                                                                            standard-input = "5226727327238584" ;
                                                                                                        }
                                                                                                    ] ;
                                                                                            } ;
                                                                                        configuration = { exit-code = 132 ; } ;
                                                                                    }
                                                                            )
                                                                            implementation
                                                                            check
                                                                        ] ;
                                                                } ;
                                                        in eval.config.check.output  ;
                                                description = "with standard-input" ;
                                                enable = true ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        check.configuration =
                                                                                            {
                                                                                                invocations =
                                                                                                    [
                                                                                                        {
                                                                                                            arguments = [ "3296976568822416" "1713359564735146" ] ;
                                                                                                            standard-error = builtins.toJSON ( { arguments = [ "3296976568822416" "1713359564735146" ] ; } ) ;
                                                                                                            standard-input = null ;
                                                                                                        }
                                                                                                    ] ;
                                                                                            } ;
                                                                                        configuration = { exit-code = 132 ; } ;
                                                                                    }
                                                                            )
                                                                            implementation
                                                                            check
                                                                        ] ;
                                                                } ;
                                                        in eval.config.check.output ;
                                                description = "without standard-input" ;
                                                enable = true ;
                                            }
                                        ] ;
                                    imports = [ implementation check ] ;
                                    key = "3111117138225881" ;
                                    options.checks =
                                        lib.mkOption
                                            {
                                                type =
                                                    let
                                                        type =
                                                            lib.types.submodule
                                                                {
                                                                    options =
                                                                        {
                                                                            check = lib.mkOption { type = lib.types.package ; } ;
                                                                            description = lib.mkOption { type = lib.types.str ; } ;
                                                                            enable = lib.mkOption { type = lib.types.bool ; } ;
                                                                        } ;
                                                                } ;
                                                            in lib.types.listOf type ;
                                            } ;
                                } ;
                        implementation =
                            { config , lib , options , pkgs , ... } :
                                {
                                    config =
                                        {
                                            internal =
                                                {
                                                     execute =
                                                        check-configuration :
                                                            pkgs.writeShellApplication
                                                                {
                                                                    name = "failure" ;
                                                                    runtimeEnv =
                                                                        {
                                                                            EXIT_CODE = builtins.toString config.configuration.exit-code ;
                                                                        } ;
                                                                    runtimeInputs =
                                                                        [
                                                                            ( if check-configuration == null || check-configuration.packages.coreutils == null then config.configuration.packages.coreutils else check-configuration.packages.coreutils )
                                                                            ( if check-configuration == null || check-configuration.packages.jq == null then config.configuration.packages.jq else check-configuration.packages.jq )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "check" ;
                                                                                        runtimeEnv =
                                                                                            {
                                                                                                FLAG = if check-configuration == null then "" else check-configuration.flag ;
                                                                                                INVOCATIONS = if check-configuration == null then "" else builtins.toFile "invocations.json" ( builtins.toJSON check-configuration.invocations ) ;
                                                                                                IS_CHECK = if check-configuration == null then "false" else "true" ;
                                                                                            } ;
                                                                                        runtimeInputs =
                                                                                            [
                                                                                                ( if check-configuration == null || check-configuration.packages.coreutils == null then config.configuration.packages.coreutils else check-configuration.packages.coreutils )
                                                                                                ( if check-configuration == null || check-configuration.packages.jq == null then config.configuration.packages.jq else check-configuration.packages.jq )
                                                                                            ] ;
                                                                                        text =
                                                                                            ''
                                                                                                ARGUMENTS_JSON="$1"
                                                                                                HAS_STANDARD_INPUT="$2"
                                                                                                STANDARD_INPUT="$3"
                                                                                                STANDARD_ERROR="$4"
                                                                                                if [[ "$IS_CHECK" == true ]]
                                                                                                then
                                                                                                    if ! jq \
                                                                                                        --sort-keys \
                                                                                                        --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                                                        --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                                                        --arg STANDARD_INPUT "$STANDARD_INPUT" \
                                                                                                        --arg STANDARD_ERROR "$STANDARD_ERROR" \
                                                                                                        '
                                                                                                            {
                                                                                                                "arguments" : $ARGUMENTS ,
                                                                                                                "standard-input" : ( if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end ) ,
                                                                                                                "standard-error" : $STANDARD_ERROR
                                                                                                            } as $observed |
                                                                                                            any(.[]; . == $observed)
                                                                                                        ' "$INVOCATIONS" > /dev/null 2>&1
                                                                                                    then
                                                                                                        jq \
                                                                                                        --null-input \
                                                                                                        --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                                                        --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                                                        --arg STANDARD_INPUT "$STANDARD_INPUT" \
                                                                                                        --arg STANDARD_ERROR "$STANDARD_ERROR" \
                                                                                                        '{
                                                                                                            "arguments" : $ARGUMENTS ,
                                                                                                            "standard-input" : ( if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end ) ,
                                                                                                            "standard-error" : $STANDARD_ERROR
                                                                                                        }' > "$FLAG"
                                                                                                    fi
                                                                                                fi
                                                                                            '' ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                    text =
                                                                        ''
                                                                            readonly EXIT_CODE
                                                                            ARGUMENTS_JSON="$( jq --null-input --args --sort-keys '$ARGS.positional' "$0" )" || exit 119
                                                                            readonly ARGUMENTS_JSON
                                                                            if [[ -t 0 ]]
                                                                            then
                                                                                STANDARD_ERROR="$( jq --null-input --args --sort-keys '{ "arguments" : $ARGS.positional }' "$@" )" || exit 118
                                                                                readonly STANDARD_ERROR
                                                                                check "$ARGUMENTS_JSON" false "" "$STANDARD_ERROR"
                                                                            else
                                                                                STANDARD_INPUT="$( cat )" || exit 155
                                                                                readonly STANDARD_INPUT
                                                                                STANDARD_ERROR="$( jq --args --raw-input --slurp --sort-keys '{ "arguments" : $ARGS.positional , "standard-input" : . }' "$@" <<< "$STANDARD_INPUT" )" || exit 115
                                                                                readonly STANDARD_ERROR
                                                                                check "$ARGUMENTS_JSON" true "$STANDARD_INPUT" "$OBSERVED_STANDARD_ERROR"
                                                                            fi
                                                                            printf '%s\n' "$STANDARD_ERROR" >&2
                                                                            exit "$EXIT_CODE"
                                                                        '' ;
                                                                } ;
                                                } ;
                                            outputs = builtins.mapAttrs ( name : value : value null ) config.internal ;
                                        } ;
                                    key = "3978893115954812" ;
                                    options =
                                        {
                                            configuration =
                                                {
                                                    exit-code = lib.mkOption { default = 187 ; type = lib.types.ints.between 1 255 ; } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            internal = builtins.mapAttrs ( name : value : ( builtins.removeAttrs value [ "default" ] ) // { readOnly = true ; type = lib.types.functionTo value.type ; } ) options.outputs ;
                                            outputs =
                                                {
                                                    execute = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                } ;
                                        } ;
                                } ;
                        in
                            {
                                check = check ;
                                checks = checks ;
                                implementation = implementation ;
                            } ;
            } ;
}

{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    let
                        base =
                            { config , lib , pkgs , ... } :
                                {
                                    config.failure =
                                        {
                                            outputs =
                                                {
                                                    execute =
                                                        pkgs.writeShellApplication
                                                            {
                                                                name = "failure" ;
                                                                runtimeEnv =
                                                                    {
                                                                        EXIT_CODE = builtins.toString config.failure.configuration.exit-code ;
                                                                    } ;
                                                                runtimeInputs = [ pkgs.coreutils pkgs.jq ] ;
                                                                text =
                                                                    ''
                                                                        readonly EXIT_CODE
                                                                        if [[ -e /dev/fd/0 ]]
                                                                        then
                                                                            jq --args --raw-input --slurp --sort-keys '{ "arguments" : $ARGS.positional , "standard-input" : . }' "$@" >&2
                                                                        else
                                                                            jq --null-input --args --sort-keys '{ "arguments" : $ARGS.positional }' "$@" >&2
                                                                        fi
                                                                        exit "$EXIT_CODE"
                                                                    '' ;
                                                            } ;
                                                } ;
                                        } ;
                                    options.failure =
                                        {
                                            configuration =
                                                {
                                                    exit-code = lib.mkOption { default = 187 ; type = lib.types.ints.between 1 255 ; } ;
                                                } ;
                                            outputs =
                                                {
                                                    execute = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                } ;
                                        } ;
                                } ;
                        check =
                            { config , lib , pkgs , ... } :
                                {
                                    config.failure =
                                        {
                                            outputs =
                                                {
                                                    check =
                                                        { arguments , standard-error , standard-input } :
                                                            pkgs.testers.runNixOSTest
                                                                {
                                                                    name = "check" ;
                                                                    nodes.local =
                                                                        { config , ... } :
                                                                            {
                                                                                config.environment.systemPackages =
                                                                                    [
                                                                                        (
                                                                                            pkgs.writeShellApplication
                                                                                                {
                                                                                                    name = "execute" ;
                                                                                                    runtimeEnv =
                                                                                                        {
                                                                                                            ARGUMENTS_FILE = builtins.toFile "arguments" ( builtins.toJSON arguments ) ;
                                                                                                            CHECK_DIRECTORY = "/build/3334782112764148/failure" ;
                                                                                                            STANDARD_INPUT_FILE =
                                                                                                                if builtins.typeOf standard-input == "null" then ""
                                                                                                                else builtins.toFile "standard-input" ( builtins.toJSON standard-input ) ;
                                                                                                            STANDARD_ERROR_FILE = builtins.toFile "standard-error" ( builtins.toJSON standard-error ) ;
                                                                                                            STATUS = builtins.toString config.failure.configuration.exit-code ;
                                                                                                        } ;
                                                                                                    runtimeInputs = [ config.failure.outputs.execute pkgs.coreutils pkgs.diffutils pkgs.jq ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            readonly ARGUMENTS_FILE CHECK_DIRECTORY STANDARD_INPUT_FILE STANDARD_ERROR_FILE STATUS
                                                                                                            mkdir --parents "$CHECK_DIRECTORY/expected"
                                                                                                            jq --sort-keys '.' "$STANDARD_ERROR_FILE" > "$CHECK_DIRECTORY/expected/standard-error"
                                                                                                            touch "$CHECK_DIRECTORY/expected/standard-output"
                                                                                                            echo "$STATUS" > "$CHECK_DIRECTORY/expected/status"
                                                                                                            mkdir --parents "$CHECK_DIRECTORY/observed"
                                                                                                            mapfile -t ARGUMENTS < <( jq --raw-output '.[] | tostring' "$ARGUMENTS_FILE" )
                                                                                                            readonly ARGUMENTS
                                                                                                            if [[ -n "$STANDARD_INPUT_FILE" ]]
                                                                                                            then
                                                                                                                if failure "${ "$" }{ARGUMENTS[@]}" < "$STANDARD_INPUT_FILE" > "$CHECK_DIRECTORY/observed/standard-output" 2> "$CHECK_DIRECTORY/observed/standard-error"
                                                                                                                then
                                                                                                                    echo "$?" > "$CHECK_DIRECTORY/observed/status"
                                                                                                                else
                                                                                                                    echo "$?" > "$CHECK_DIRECTORY/observed/status"
                                                                                                                fi
                                                                                                            else
                                                                                                                exec 0<&-
                                                                                                                if failure "${ "$" }{ARGUMENTS[@]}" > "$CHECK_DIRECTORY/observed/standard-output" 2> "$CHECK_DIRECTORY/observed/standard-error"
                                                                                                                then
                                                                                                                    echo "$?" > "$CHECK_DIRECTORY/observed/status"
                                                                                                                else
                                                                                                                    echo "$?" > "$CHECK_DIRECTORY/observed/status"
                                                                                                                fi
                                                                                                            fi
                                                                                                            diff --recursive --unified "$CHECK_DIRECTORY/expected" "$CHECK_DIRECTORY/observed"
                                                                                                        '' ;
                                                                                                }
                                                                                        )
                                                                                    ] ;
                                                                                imports = [ base check ] ;
                                                                            } ;
                                                                    testScript =
                                                                        ''
                                                                            local.wait_for_unit("multi-user.target")
                                                                            local.succeed("execute")
                                                                        '' ;
                                                                } ;
                                                } ;
                                        } ;
                                    options.failure =
                                        {
                                            outputs =
                                                {
                                                    check = lib.mkOption { readOnly = true ; type = lib.types.functionTo lib.types.package ; } ;
                                                } ;
                                        } ;
                                } ;
                        checks =
                            { config , lib , pkgs , ... } :
                                {
                                    config.failure.checks =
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
                                                                                        config.failure.configuration = { exit-code = 132 ; } ;
                                                                                    }
                                                                            )
                                                                            base
                                                                            check
                                                                        ] ;
                                                                } ;
                                                        in eval.config.failure.outputs.check { arguments = [ "7137711633826735" 8857217555231995 ] ; standard-error = { arguments = [ "7137711633826735" "8857217555231995" ] ; standard-input = "5226727327238584" ; } ; standard-input = 5226727327238584 ; } ;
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
                                                                                        config.failure.configuration = { exit-code = 132 ; } ;
                                                                                    }
                                                                            )
                                                                            base
                                                                            check
                                                                        ] ;
                                                                } ;
                                                        in eval.config.failure.outputs.check { arguments = [ "3296976568822416" 1713359564735146 ] ; standard-error = { arguments = [ "3296976568822416" "1713359564735146" ] ; } ; standard-input = null ; } ;
                                                description = "without standard-input" ;
                                                enable = true ;
                                            }
                                        ] ;
                                    imports = [ base check ] ;
                                    options.failure.checks =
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
                        in
                            { ... } :
                                {
                                    imports = [ base check checks ] ;
                                    key = "1915775547886488" ;
                                } ;
            } ;
}
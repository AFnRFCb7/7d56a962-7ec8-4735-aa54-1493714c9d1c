
{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    let
                        implementation =
                            { config , lib , pkgs , ... } :
                                {
                                    config.outputs.execute =
                                        pkgs.writeShellApplication
                                            {
                                                name = "failure" ;
                                                runtimeEnv =
                                                    {
                                                        EXIT_CODE = builtins.toString config.configuration.exit-code ;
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
                                    key = "3978893115954812" ;
                                    options =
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
                                    config.check.output =
                                        pkgs.testers.runNixOSTest
                                            {
                                                name = "check" ;
                                                nodes.local =
                                                    let
                                                        configuration_ = config.configuration ;
                                                        configuration__ = config.check.configuration ;
                                                        in
                                                            { config , ... } :
                                                                {
                                                                    config =
                                                                        {
                                                                            configuration = configuration_ ;
                                                                            environment.systemPackages =
                                                                                [
                                                                                    (
                                                                                        pkgs.writeShellApplication
                                                                                            {
                                                                                                name = "execute" ;
                                                                                                runtimeEnv =
                                                                                                    {
                                                                                                        ARGUMENTS_FILE = builtins.toFile "arguments" ( builtins.toJSON configuration__.arguments ) ;
                                                                                                        CHECK_DIRECTORY = "/build/3334782112764148/failure" ;
                                                                                                        STANDARD_INPUT_FILE =
                                                                                                            if builtins.typeOf configuration__.standard-input == "null" then ""
                                                                                                            else builtins.toFile "standard-input" ( builtins.toString configuration__.standard-input ) ;
                                                                                                        STANDARD_ERROR_FILE = builtins.toFile "standard-error" ( builtins.toString configuration__.standard-error ) ;
                                                                                                        STATUS = builtins.toString configuration_.exit-code ;
                                                                                                    } ;
                                                                                                runtimeInputs = [ config.outputs.execute pkgs.coreutils pkgs.diffutils pkgs.jq ] ;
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
                                                                        } ;
                                                                    imports = [ implementation check ] ;
                                                                } ;
                                                testScript =
                                                    ''
                                                        local.wait_for_unit("multi-user.target")
                                                        local.succeed("execute")
                                                    '' ;
                                        } ;
                                    key = "6411564753423742" ;
                                    options.check =
                                        {
                                            configuration =
                                                {
                                                    arguments = lib.mkOption { default = [ ] ; type = lib.types.listOf lib.types.str ; } ;
                                                    standard-error = lib.mkOption { type = lib.types.str ; } ;
                                                    standard-input = lib.mkOption { default = null ; type = lib.types.nullOr lib.types.str ; } ;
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
                                                                                                arguments = [ "7137711633826735" "8857217555231995" ] ;
                                                                                                standard-error = builtins.toJSON ( { arguments = [ "7137711633826735" "8857217555231995" ] ; standard-input = "5226727327238584" ; } ) ;
                                                                                                standard-input = "5226727327238584" ;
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
                                                                                                arguments = [ "3296976568822416" "1713359564735146" ] ;
                                                                                                standard-error = builtins.toJSON ( { arguments = [ "3296976568822416" "1713359564735146" ] ; } ) ;
                                                                                                standard-input = null ;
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
                        in
                            {
                                check = check ;
                                checks = checks ;
                                implementation = implementation ;
                            } ;
            } ;
}

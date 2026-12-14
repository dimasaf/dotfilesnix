_: {
  flake.templates = {
    node = {
      path = ../../templates/node;
      description = "Node.js development environment (direnv + flake)";
    };
    go = {
      path = ../../templates/go;
      description = "Go development environment (direnv + flake)";
    };
    java = {
      path = ../../templates/java;
      description = "Java development environment (direnv + flake)";
    };
  };
}

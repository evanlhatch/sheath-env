"""Sheath CLI - interactive project initialization."""
import typer

app = typer.Typer(help="Sheath - typed abstraction layer for Nix")

@app.command()
def init():
    """Initialize a new sheath project interactively."""
    typer.echo("sheath init - TODO: implement interactive setup")
    # Future: prompt for project name, profiles, generate sheath.nix + flake.nix

@app.command()
def up():
    """Start development services."""
    typer.echo("sheath up - TODO: implement service startup")

@app.command()
def status():
    """Show project status."""
    typer.echo("sheath status - TODO: implement status display")

if __name__ == "__main__":
    app()

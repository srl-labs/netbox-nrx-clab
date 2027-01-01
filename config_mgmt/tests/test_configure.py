import json
import sys
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock

import configure
import jinja2
import pytest


@pytest.fixture
def deployment():
    return {
        "configs": [{"path": "interface", "config": "{}"}],
        "device": SimpleNamespace(name="spine"),
        "commit": True,
        "username": "admin",
        "password": "test",
        "prefix": "",
    }


def response(payload):
    result = Mock()
    result.json.return_value = payload
    return result


def test_diff_error_stops_before_set(monkeypatch, caplog, deployment):
    post = Mock(return_value=response({"error": {"message": "invalid schema"}}))
    monkeypatch.setattr(configure.requests, "post", post)

    assert configure.deploy_jsonrpc_config(**deployment) is False
    assert "JSON-RPC diff failed" in caplog.text
    assert post.call_count == 1


def test_set_error_is_not_reported_as_success(monkeypatch, caplog, deployment):
    post = Mock(side_effect=[
        response({"result": ["a change"]}),
        response({"error": {"message": "commit rejected"}}),
    ])
    monkeypatch.setattr(configure.requests, "post", post)

    assert configure.deploy_jsonrpc_config(**deployment) is False
    assert "JSON-RPC set failed" in caplog.text
    assert post.call_count == 2


def test_successful_set(monkeypatch, deployment):
    post = Mock(side_effect=[
        response({"result": ["a change"]}),
        response({"result": []}),
    ])
    monkeypatch.setattr(configure.requests, "post", post)

    assert configure.deploy_jsonrpc_config(**deployment) is True
    assert post.call_count == 2


def test_main_stops_on_deployment_failure(monkeypatch, tmp_path):
    device = SimpleNamespace(
        name="spine",
        platform=SimpleNamespace(slug="sr-linux"),
        role=SimpleNamespace(slug="spine"),
    )
    netbox = Mock()
    netbox.dcim.devices.filter.return_value = [device, device]
    environment = Mock()
    environment.get_template.return_value.render.return_value = "{}"
    deploy = Mock(return_value=False)
    template_dir = Path(__file__).resolve().parents[1] / "templates"

    monkeypatch.setattr(sys, "argv", [
        "configure.py", "-t", "test", "-H", "http://localhost",
        "-T", str(template_dir), "-c", str(tmp_path),
    ])
    monkeypatch.setattr(configure.pynetbox, "api", Mock(return_value=netbox))
    monkeypatch.setattr(configure.jinja2, "Environment", Mock(return_value=environment))
    monkeypatch.setattr(configure, "build_template_vars", Mock(return_value={}))
    monkeypatch.setattr(configure, "deploy_jsonrpc_config", deploy)

    assert configure.main() == 1
    assert deploy.call_count == 1


def test_evpn_community_field():
    template_path = Path(__file__).resolve().parents[1] / "templates" / "spine_network-instance.j2"
    template = jinja2.Template(template_path.read_text())
    device = SimpleNamespace(
        location=SimpleNamespace(name="Pod 1", slug="pod-1"),
        primary_ip4=SimpleNamespace(address="172.20.1.11/32"),
    )
    config = json.loads(template.render(
        device=device, interfaces={}, peers={}, device_tags=[], isis_address=""
    ))
    evpn = config["network-instance"][1]["protocols"]["bgp"]["afi-safi"][0]

    assert evpn["send-community-type"] == ["standard", "large"]
    assert "send-community" not in evpn
